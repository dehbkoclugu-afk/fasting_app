import 'dart:convert';

import 'package:fasting_app/l10n/generated/app_localizations.dart';
import 'package:fasting_app/l10n/generated/app_localizations_en.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../core/utils/glp_l10n_helpers.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../../data/database/app_database.dart';
import '../../../services/notification_service.dart';
import '../../../services/widget_service.dart';
import '../../meals/providers/meal_provider.dart';
import '../../profile/providers/settings_provider.dart';
import '../../timer/providers/water_provider.dart';
import 'glp_backup.dart';

class CycleDaySummary {
  final int cycleDay; // 1..7
  final double avgSideEffectScore;
  final double avgFoodNoise;
  final int sampleCount;

  const CycleDaySummary({
    required this.cycleDay,
    required this.avgSideEffectScore,
    required this.avgFoodNoise,
    required this.sampleCount,
  });
}

class GlpState {
  final List<GlpInjection> injections;
  final List<SymptomLog> symptoms;
  final List<BodyMetric> weightHistory;
  final bool isLoading;

  const GlpState({
    this.injections = const [],
    this.symptoms = const [],
    this.weightHistory = const [],
    this.isLoading = true,
  });

  List<ShotRecord> get shotRecords => injections
      .map(
        (e) => ShotRecord(
          id: e.id,
          medicationId: e.medicationId,
          doseMg: e.doseMg,
          site: InjectionSite.fromKey(e.site),
          injectedAt: e.injectedAt,
          notes: e.notes,
        ),
      )
      .toList();

  GlpInjection? get latestInjection =>
      injections.isEmpty ? null : injections.first;

  ShotRecord? get latestShotRecord =>
      shotRecords.isEmpty ? null : shotRecords.first;

  SymptomLog? get todaySymptom {
    if (symptoms.isEmpty) return null;
    final now = DateTime.now();
    for (final log in symptoms) {
      if (log.loggedAt.year == now.year &&
          log.loggedAt.month == now.month &&
          log.loggedAt.day == now.day) {
        return log;
      }
    }
    return null;
  }

  /// Last injection timestamp per subcutaneous site for rotation visualization.
  Map<InjectionSite, DateTime> get lastUsedBySite {
    final map = <InjectionSite, DateTime>{};
    for (final inj in injections) {
      final site = InjectionSite.fromKey(inj.site);
      map.putIfAbsent(site, () => inj.injectedAt);
    }
    return map;
  }

  double levelPercentNow([DateTime? now]) =>
      GlpPharmacokinetics.levelPercentAt(shotRecords, now ?? DateTime.now());

  /// Correlates symptom severity & food noise against day of shot cycle (Day 1..7).
  List<CycleDaySummary> cycleCorrelation(int intervalDays, {DateTime? since}) {
    final maxDay = intervalDays.clamp(1, 7);
    final sumsSide = List<double>.filled(maxDay, 0);
    final sumsNoise = List<double>.filled(maxDay, 0);
    final counts = List<int>.filled(maxDay, 0);

    final filteredSymptoms = since == null
        ? symptoms
        : symptoms.where((s) => !s.loggedAt.isBefore(since)).toList();

    if (injections.isEmpty || filteredSymptoms.isEmpty) {
      return List.generate(
        maxDay,
        (i) => CycleDaySummary(
          cycleDay: i + 1,
          avgSideEffectScore: 0,
          avgFoodNoise: 0,
          sampleCount: 0,
        ),
      );
    }

    final sortedShots = [...injections]
      ..sort((a, b) => a.injectedAt.compareTo(b.injectedAt));

    for (final log in filteredSymptoms) {
      GlpInjection? prior;
      for (final shot in sortedShots) {
        if (!shot.injectedAt.isAfter(log.loggedAt)) {
          prior = shot;
        } else {
          break;
        }
      }
      if (prior == null) continue;
      final daysSince = log.loggedAt.difference(prior.injectedAt).inDays;
      if (daysSince < 0 || daysSince >= maxDay) continue;
      final sideTotal =
          (log.nausea +
              log.fatigue +
              log.constipation +
              log.reflux +
              log.headache) /
          5.0;
      sumsSide[daysSince] += sideTotal;
      sumsNoise[daysSince] += log.foodNoise.toDouble();
      counts[daysSince] += 1;
    }

    return List.generate(maxDay, (i) {
      final c = counts[i];
      return CycleDaySummary(
        cycleDay: i + 1,
        avgSideEffectScore: c > 0 ? sumsSide[i] / c : 0,
        avgFoodNoise: c > 0 ? sumsNoise[i] / c : 0,
        sampleCount: c,
      );
    });
  }

  GlpState copyWith({
    List<GlpInjection>? injections,
    List<SymptomLog>? symptoms,
    List<BodyMetric>? weightHistory,
    bool? isLoading,
  }) {
    return GlpState(
      injections: injections ?? this.injections,
      symptoms: symptoms ?? this.symptoms,
      weightHistory: weightHistory ?? this.weightHistory,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class GlpNotifier extends StateNotifier<GlpState> {
  final AppDatabase _db;
  final Ref _ref;

  GlpNotifier(this._db, this._ref) : super(const GlpState()) {
    loadAll();
  }

  Future<void> loadAll({bool syncReminders = true}) async {
    final results = await Future.wait([
      _db.getAllInjections(),
      _db.getAllSymptomLogs(),
      _db.getWeightHistory(),
    ]);
    if (!mounted) return;
    state = GlpState(
      injections: results[0] as List<GlpInjection>,
      symptoms: results[1] as List<SymptomLog>,
      weightHistory: results[2] as List<BodyMetric>,
      isLoading: false,
    );
    if (syncReminders) await _syncWidgetAndReminder();
  }

  Future<void> logShot({
    required String medicationId,
    required String brandLabel,
    required double doseMg,
    required InjectionSite site,
    required DateTime injectedAt,
    int? painLevel,
    String notes = '',
    bool decrementPen = true,
  }) async {
    await _db.insertInjection(
      GlpInjectionsCompanion(
        medicationId: Value(medicationId),
        brandLabel: Value(brandLabel),
        doseMg: Value(doseMg),
        site: Value(site.key),
        injectedAt: Value(injectedAt),
        painLevel: Value(painLevel),
        notes: Value(notes.trim()),
      ),
    );
    if (decrementPen) {
      _ref.read(settingsProvider.notifier).decrementPenDose();
    }
    await _reloadAfterShotChange();
  }

  Future<void> editShot(GlpInjection updated) async {
    await _db.updateInjection(updated);
    await _reloadAfterShotChange(editedId: updated.id);
  }

  Future<void> _reloadAfterShotChange({int? editedId}) async {
    final previous = state.latestInjection;
    await loadAll(syncReminders: false);
    if (!mounted) return;
    await _ref.read(settingsProvider.notifier).ready;
    if (!mounted) return;
    final latest = state.latestInjection;
    // Editing a historical record must not override a separately saved plan.
    if (latest != null &&
        (latest.id != previous?.id || latest.id == editedId)) {
      final settings = _ref.read(settingsProvider);
      final oldDefault = GlpMedication.byId(
        settings.medicationId,
      ).defaultIntervalDays;
      final changed = settings.medicationId != latest.medicationId;
      await _ref
          .read(settingsProvider.notifier)
          .setGlpPlan(
            medicationId: latest.medicationId,
            medicationLabel: latest.brandLabel,
            currentDoseMg: latest.doseMg,
            shotIntervalDays: changed && settings.shotIntervalDays == oldDefault
                ? GlpMedication.byId(latest.medicationId).defaultIntervalDays
                : null,
            refreshNotifications: false,
          );
    }
    await _syncWidgetAndReminder();
  }

  Future<void> deleteShot(int id) async {
    await _db.deleteInjection(id);
    await _reloadAfterShotChange();
  }

  Future<void> logSymptoms({
    required DateTime loggedAt,
    required int nausea,
    required int fatigue,
    required int constipation,
    required int reflux,
    required int headache,
    required int foodNoise,
    required int appetite,
    String notes = '',
    int? existingId,
  }) async {
    if (existingId != null) {
      await _db.updateSymptomLog(
        SymptomLog(
          id: existingId,
          loggedAt: loggedAt,
          nausea: nausea,
          fatigue: fatigue,
          constipation: constipation,
          reflux: reflux,
          headache: headache,
          foodNoise: foodNoise,
          appetite: appetite,
          notes: notes.trim(),
          createdAt: DateTime.now(),
        ),
      );
    } else {
      await _db.insertSymptomLog(
        SymptomLogsCompanion(
          loggedAt: Value(loggedAt),
          nausea: Value(nausea),
          fatigue: Value(fatigue),
          constipation: Value(constipation),
          reflux: Value(reflux),
          headache: Value(headache),
          foodNoise: Value(foodNoise),
          appetite: Value(appetite),
          notes: Value(notes.trim()),
        ),
      );
    }
    await loadAll();
  }

  Future<void> deleteSymptom(int id) async {
    await _db.deleteSymptomLog(id);
    await loadAll();
  }

  Future<void> addWeight(double weightKg, {DateTime? date}) async {
    final settings = _ref.read(settingsProvider);
    final h = settings.height;
    final bmi = (h != null && h > 0)
        ? weightKg / ((h / 100) * (h / 100))
        : null;
    final entryDate = date ?? DateTime.now();
    await _db.insertMetric(
      BodyMetricsCompanion(
        weight: Value(weightKg),
        height: Value(h),
        bmi: Value(bmi),
        date: Value(entryDate),
      ),
    );
    final latestWeight = state.weightHistory.isEmpty
        ? null
        : state.weightHistory.last;
    if (latestWeight == null || !entryDate.isBefore(latestWeight.date)) {
      _ref.read(settingsProvider.notifier).setBodyInfo(weight: weightKg);
    }
    await loadAll();
  }

  Future<void> _syncWidgetAndReminder() async {
    await _ref.read(settingsProvider.notifier).ready;
    if (!mounted) return;
    final settings = _ref.read(settingsProvider);
    final prefs = await SharedPreferences.getInstance();
    final lastShot = state.latestShotRecord;
    if (lastShot != null) {
      await prefs.setInt(
        'glp_last_shot_ms',
        lastShot.injectedAt.millisecondsSinceEpoch,
      );
    } else {
      await prefs.remove('glp_last_shot_ms');
    }
    final now = DateTime.now();
    final nextShot = GlpPharmacokinetics.nextShotTime(
      lastShot: lastShot,
      intervalDays: settings.shotIntervalDays,
      preferredWeekday: settings.preferredShotWeekday,
      reminderHour: settings.shotReminderHour,
      reminderMinute: settings.shotReminderMinute,
      now: now,
    );

    if (settings.notificationsEnabled && settings.onboardingCompleted) {
      await NotificationService().scheduleGlpShotReminder(
        nextShotTime: nextShot,
        medicationName: settings.medicationLabel,
        doseMg: settings.currentDoseMg,
        waterReminders: settings.waterReminders,
      );
    }

    final diff = nextShot.difference(now);
    final remainingLabel = diff.isNegative
        ? '0d'
        : (diff.inDays >= 1
            ? '${diff.inDays}d'
            : '${(diff.inMinutes / 60).ceil().clamp(1, 24)}h');
    final levelPercent = state.levelPercentNow(now);
    final totalHours = settings.shotIntervalDays.clamp(1, 30) * 24.0;
    final elapsedHours = state.latestShotRecord == null
        ? 0.0
        : now.difference(state.latestShotRecord!.injectedAt).inMinutes / 60.0;
    final progress = (elapsedHours / totalHours).clamp(0.0, 1.0);

    await WidgetService().updateWidget(
      isFasting: state.latestShotRecord != null,
      planName:
          '${settings.medicationLabel} ${formatDoseMg(settings.currentDoseMg)} mg',
      remainingTime: remainingLabel,
      progress: progress,
      phaseName: '${levelPercent.round()}%',
    );
  }

  /// The last 30 local calendar dates, including today. No implicit zeroes
  /// for missing days or profile-weight fallback for an empty reporting period.
  Future<String> buildDoctorSummaryText({
    required String title,
    required String disclaimer,
    AppLocalizations? l10n,
    DateTime? asOf,
  }) async {
    final labels = l10n ?? AppLocalizationsEn();
    final now = asOf ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day - 29);
    bool inPeriod(DateTime d) => !d.isBefore(start) && !d.isAfter(now);
    final meals = await _db.getMealsInRange(
      start,
      now.add(const Duration(seconds: 1)),
    );
    final water = await _db.getWaterInRange(
      start,
      now.add(const Duration(seconds: 1)),
    );
    final weights = state.weightHistory.where((e) => inPeriod(e.date)).toList();
    final shots = state.injections
        .where((e) => inPeriod(e.injectedAt))
        .toList();
    final symptoms = state.symptoms.where((e) => inPeriod(e.loggedAt)).toList();
    final numbers = NumberFormat('0.##', labels.localeName);
    await initializeDateFormatting(labels.localeName);
    final dates = DateFormat.yMd(labels.localeName);
    final absent = labels.bodyMetrics_noData;
    final settings = _ref.read(settingsProvider);
    final buf = StringBuffer()
      ..writeln(title)
      ..writeln('${dates.format(start)} – ${dates.format(now)}')
      ..writeln()
      ..writeln(labels.glp_planSettingsTitle)
      ..writeln(
        '${settings.medicationLabel} · ${numbers.format(settings.currentDoseMg)} mg / ${settings.shotIntervalDays} ${settings.shotIntervalDays == 1 ? labels.glp_perDay : labels.common_days}',
      )
      ..writeln()
      ..writeln(labels.profile_weight);
    if (weights.isEmpty) {
      buf.writeln(absent);
    } else {
      for (final w in [weights.first, if (weights.length > 1) weights.last]) {
        buf.writeln('${dates.format(w.date)} · ${numbers.format(w.weight)} kg');
      }
      if (weights.length > 1) {
        buf.writeln(
          '${labels.glp_weightChangeLabel}: ${numbers.format(weights.last.weight! - weights.first.weight!)} kg',
        );
      }
    }
    int days(Iterable<DateTime> dates) =>
        dates.map((d) => DateTime(d.year, d.month, d.day)).toSet().length;
    final mealDays = days(meals.map((m) => m.dateTime_));
    final waterDays = days(water.map((w) => w.date));
    void daily(String name, Iterable<num> values, int count, String unit) {
      final value = count == 0
          ? absent
          : '${numbers.format(values.reduce((a, b) => a + b) / count)} $unit / ${labels.glp_perDay} ($count/30 ${labels.common_days})';
      buf.writeln('$name: $value');
    }

    buf
      ..writeln()
      ..writeln(labels.stats_average);
    daily(labels.meals_protein, meals.map((m) => m.protein), mealDays, 'g');
    daily(labels.glp_fiberLabel, meals.map((m) => m.fiber), mealDays, 'g');
    daily(labels.water_title, water.map((w) => w.amountMl), waterDays, 'ml');
    buf
      ..writeln()
      ..writeln('${labels.glp_symptomCheckInTitle} (${symptoms.length})');
    if (symptoms.isEmpty) {
      buf.writeln(absent);
    } else {
      void average(String name, int Function(SymptomLog) score, int max) {
        final value =
            symptoms.map(score).reduce((a, b) => a + b) / symptoms.length;
        buf.writeln('$name: ${numbers.format(value)} / $max');
      }

      average(labels.glp_symptomNausea, (s) => s.nausea, 3);
      average(labels.glp_symptomFatigue, (s) => s.fatigue, 3);
      average(labels.glp_symptomConstipation, (s) => s.constipation, 3);
      average(labels.glp_symptomReflux, (s) => s.reflux, 3);
      average(labels.glp_symptomHeadache, (s) => s.headache, 3);
      average(labels.glp_foodNoiseLabel, (s) => s.foodNoise, 5);
      average(labels.glp_appetiteLabel, (s) => s.appetite, 5);
    }
    buf
      ..writeln()
      ..writeln('${labels.glp_shotHistoryTitle} (${shots.length})');
    if (shots.isEmpty) buf.writeln(absent);
    for (final shot in shots) {
      final site = localizedSiteName(labels, InjectionSite.fromKey(shot.site));
      buf.writeln(
        '${dates.format(shot.injectedAt)} · ${shot.brandLabel} ${numbers.format(shot.doseMg)} mg · $site${shot.notes.isEmpty ? "" : " · ${shot.notes}"}',
      );
    }
    return (buf
          ..writeln()
          ..writeln(disclaimer))
        .toString();
  }

  /// Exports all local GLP-1 data as a portable JSON string (zero cloud lock-in).
  Future<String> exportBackupJson() => _db.transaction(() async {
    final shots = await _db.getAllInjections();
    final symptoms = await _db.getAllSymptomLogs();
    final allMeals = await _db.getAllMeals();
    final allWater = await _db.getAllWater();
    final allMetrics = await _db.getAllMetrics();
    final payload = {
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'injections': shots
          .map(
            (e) => {
              'medicationId': e.medicationId,
              'brandLabel': e.brandLabel,
              'doseMg': e.doseMg,
              'site': e.site,
              'injectedAt': e.injectedAt.toIso8601String(),
              'painLevel': e.painLevel,
              'notes': e.notes,
            },
          )
          .toList(),
      'symptoms': symptoms
          .map(
            (s) => {
              'loggedAt': s.loggedAt.toIso8601String(),
              'nausea': s.nausea,
              'fatigue': s.fatigue,
              'constipation': s.constipation,
              'reflux': s.reflux,
              'headache': s.headache,
              'foodNoise': s.foodNoise,
              'appetite': s.appetite,
              'notes': s.notes,
            },
          )
          .toList(),
      'metrics': allMetrics
          .map(
            (m) => {
              'weight': m.weight,
              'height': m.height,
              'bmi': m.bmi,
              'date': m.date.toIso8601String(),
            },
          )
          .toList(),
      'meals': allMeals
          .map(
            (m) => {
              'name': m.name,
              'calories': m.calories,
              'protein': m.protein,
              'fiber': m.fiber,
              'carbs': m.carbs,
              'fat': m.fat,
              'mealType': m.mealType,
              'dateTime': m.dateTime_.toIso8601String(),
            },
          )
          .toList(),
      'water': allWater
          .map(
            (w) => {'amountMl': w.amountMl, 'date': w.date.toIso8601String()},
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  });

  Future<int> importBackupJson(String jsonStr) async =>
      restoreBackup(GlpBackup.parse(jsonStr));

  Future<int> restoreBackup(GlpBackup backup) async {
    await _db.restoreAllGlpData(
      // v2 exports newest first. Insert oldest first so a timestamp tie
      // keeps the original latest record when SQLite assigns new IDs.
      injections: backup.injections.reversed.toList(),
      symptoms: backup.symptoms,
      metrics: backup.metrics,
      mealEntries: backup.meals,
      waterEntries: backup.water,
    );
    await loadAll();
    await _ref.read(mealProvider.notifier).loadToday();
    await _ref.read(waterProvider.notifier).loadToday();
    return backup.count;
  }
}

final glpProvider = StateNotifierProvider<GlpNotifier, GlpState>((ref) {
  final db = ref.watch(databaseProvider);
  return GlpNotifier(db, ref);
});

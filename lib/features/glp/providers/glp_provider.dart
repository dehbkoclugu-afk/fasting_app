import 'dart:convert';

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

  double estimatedLevelNow([DateTime? now]) =>
      GlpPharmacokinetics.estimateLevelAt(shotRecords, now ?? DateTime.now());

  /// Correlates symptom severity & food noise against day of shot cycle (Day 1..7).
  List<CycleDaySummary> cycleCorrelation(int intervalDays) {
    final maxDay = intervalDays.clamp(1, 7);
    final sumsSide = List<double>.filled(maxDay, 0);
    final sumsNoise = List<double>.filled(maxDay, 0);
    final counts = List<int>.filled(maxDay, 0);

    if (injections.isEmpty || symptoms.isEmpty) {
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

    for (final log in symptoms) {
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

  Future<void> loadAll() async {
    final results = await Future.wait([
      _db.getAllInjections(),
      _db.getAllSymptomLogs(),
      _db.getWeightHistory(),
    ]);
    state = GlpState(
      injections: results[0] as List<GlpInjection>,
      symptoms: results[1] as List<SymptomLog>,
      weightHistory: results[2] as List<BodyMetric>,
      isLoading: false,
    );
    await _syncWidgetAndReminder();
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
    // Keep active settings in sync with latest dose if newer.
    final latest = state.latestInjection;
    if (latest == null || !injectedAt.isBefore(latest.injectedAt)) {
      final settings = _ref.read(settingsProvider);
      // Switching e.g. weekly semaglutide to daily liraglutide must also
      // switch the reminder interval. Awaited so this reschedule (which reads
      // the previous last-shot time) finishes before loadAll's correct one.
      await _ref.read(settingsProvider.notifier).setGlpPlan(
        medicationId: medicationId,
        medicationLabel: brandLabel,
        currentDoseMg: doseMg,
        shotIntervalDays: medicationId != settings.medicationId
            ? GlpMedication.byId(medicationId).defaultIntervalDays
            : null,
      );
    }
    await loadAll();
  }

  Future<void> editShot(GlpInjection updated) async {
    await _db.updateInjection(updated);
    await loadAll();
    final latest = state.latestInjection;
    if (latest != null && latest.id == updated.id) {
      await _ref.read(settingsProvider.notifier).setGlpPlan(
        medicationId: updated.medicationId,
        medicationLabel: updated.brandLabel,
        currentDoseMg: updated.doseMg,
      );
      await _syncWidgetAndReminder();
    }
  }

  Future<void> deleteShot(int id) async {
    await _db.deleteInjection(id);
    await loadAll();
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
    final bmi = (h != null && h > 0) ? weightKg / ((h / 100) * (h / 100)) : null;
    final entryDate = date ?? DateTime.now();
    await _db.insertMetric(
      BodyMetricsCompanion(
        weight: Value(weightKg),
        height: Value(h),
        bmi: Value(bmi),
        date: Value(entryDate),
      ),
    );
    final latestWeight =
        state.weightHistory.isEmpty ? null : state.weightHistory.last;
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

    if (settings.notificationsEnabled) {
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
        : (diff.inDays >= 1 ? '${diff.inDays}d' : '${diff.inHours}h');
    final levelMg = state.estimatedLevelNow(now);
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
      phaseName: '${levelMg.toStringAsFixed(2)} mg',
    );
  }

  /// Generates a concise 1-page clinical summary text for doctor appointments.
  Future<String> buildDoctorSummaryText({
    required String title,
    required String disclaimer,
  }) async {
    final settings = _ref.read(settingsProvider);
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final recentMeals = await _db.getMealsInRange(thirtyDaysAgo, now);
    final recentWater = await _db.getWaterInRange(thirtyDaysAgo, now);

    // Group meals & water by day to compute true logged-day averages.
    final proteinByDay = <String, double>{};
    final fiberByDay = <String, double>{};
    for (final m in recentMeals) {
      final k = '${m.dateTime_.year}-${m.dateTime_.month}-${m.dateTime_.day}';
      proteinByDay[k] = (proteinByDay[k] ?? 0) + m.protein;
      fiberByDay[k] = (fiberByDay[k] ?? 0) + m.fiber;
    }
    final waterByDay = <String, int>{};
    for (final w in recentWater) {
      final k = '${w.date.year}-${w.date.month}-${w.date.day}';
      waterByDay[k] = (waterByDay[k] ?? 0) + w.amountMl;
    }

    final avgProtein = proteinByDay.isEmpty
        ? 0.0
        : proteinByDay.values.reduce((a, b) => a + b) / proteinByDay.length;
    final avgFiber = fiberByDay.isEmpty
        ? 0.0
        : fiberByDay.values.reduce((a, b) => a + b) / fiberByDay.length;
    final avgWater = waterByDay.isEmpty
        ? 0.0
        : waterByDay.values.reduce((a, b) => a + b) / waterByDay.length;

    final weights = state.weightHistory;
    final startW = weights.isNotEmpty ? weights.first.weight : settings.weight;
    final currentW = weights.isNotEmpty ? weights.last.weight : settings.weight;
    final deltaW = (startW != null && currentW != null)
        ? currentW - startW
        : null;

    final recentSymptoms = state.symptoms
        .where((s) => s.loggedAt.isAfter(thirtyDaysAgo))
        .toList();
    double avgOf(int Function(SymptomLog) f) => recentSymptoms.isEmpty
        ? 0
        : recentSymptoms.map(f).reduce((a, b) => a + b) / recentSymptoms.length;

    final buf = StringBuffer()
      ..writeln('====================================')
      ..writeln(title)
      ..writeln('Generated: ${now.toIso8601String().substring(0, 10)}')
      ..writeln('====================================')
      ..writeln(
        'Medication: ${settings.medicationLabel} (${formatDoseMg(settings.currentDoseMg)} mg, every ${settings.shotIntervalDays}d)',
      )
      ..writeln('Total Logged Shots: ${state.injections.length}')
      ..writeln('');

    if (startW != null && currentW != null) {
      final deltaStr = deltaW != null
          ? '${deltaW >= 0 ? '+' : ''}${deltaW.toStringAsFixed(1)} kg'
          : '-';
      buf.writeln(
        'Weight: Start ${startW.toStringAsFixed(1)} kg -> Current ${currentW.toStringAsFixed(1)} kg ($deltaStr)',
      );
      if (settings.targetWeight != null) {
        buf.writeln(
          'Goal Weight: ${settings.targetWeight!.toStringAsFixed(1)} kg',
        );
      }
      buf.writeln('');
    }

    buf
      ..writeln('30-Day Nutrition & Hydration Averages:')
      ..writeln(
        '- Protein: ${avgProtein.toStringAsFixed(0)} g / day (Goal: ${settings.proteinGoalGrams} g)',
      )
      ..writeln(
        '- Fiber: ${avgFiber.toStringAsFixed(0)} g / day (Goal: ${settings.fiberGoalGrams} g)',
      )
      ..writeln(
        '- Water: ${avgWater.toStringAsFixed(0)} ml / day (Goal: ${settings.waterGoalMl} ml)',
      )
      ..writeln('')
      ..writeln('30-Day Symptoms & Food Noise (${recentSymptoms.length} logs):')
      ..writeln('- Nausea: ${avgOf((s) => s.nausea).toStringAsFixed(1)} / 3')
      ..writeln('- Fatigue: ${avgOf((s) => s.fatigue).toStringAsFixed(1)} / 3')
      ..writeln(
        '- Constipation: ${avgOf((s) => s.constipation).toStringAsFixed(1)} / 3',
      )
      ..writeln('- Reflux: ${avgOf((s) => s.reflux).toStringAsFixed(1)} / 3')
      ..writeln(
        '- Headache: ${avgOf((s) => s.headache).toStringAsFixed(1)} / 3',
      )
      ..writeln(
        '- Food Noise: ${avgOf((s) => s.foodNoise).toStringAsFixed(1)} / 5',
      )
      ..writeln('')
      ..writeln('Recent Shots (up to 8):');

    for (final inj in state.injections.take(8)) {
      final d = inj.injectedAt.toIso8601String().substring(0, 10);
      buf.writeln(
        '- $d | ${inj.brandLabel} ${formatDoseMg(inj.doseMg)} mg | ${inj.site}${inj.notes.isNotEmpty ? ' | ${inj.notes}' : ''}',
      );
    }

    buf
      ..writeln('')
      ..writeln('Note: $disclaimer');

    return buf.toString();
  }

  /// Exports all local GLP-1 data as a portable JSON string (zero cloud lock-in).
  Future<String> exportBackupJson() async {
    final allMeals = await _db.getAllMeals();
    final allWater = await _db.getAllWater();
    final allMetrics = await _db.getAllMetrics();
    final payload = {
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'injections': state.injections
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
      'symptoms': state.symptoms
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
            (w) => {
              'amountMl': w.amountMl,
              'date': w.date.toIso8601String(),
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Imports a previously exported JSON backup cleanly into SQLite.
  Future<int> importBackupJson(String jsonStr) async {
    final decoded = jsonDecode(jsonStr);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup JSON');
    }

    final injections = ((decoded['injections'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (e) => GlpInjectionsCompanion(
            medicationId: Value((e['medicationId'] as String?) ?? 'semaglutide'),
            brandLabel: Value((e['brandLabel'] as String?) ?? 'Semaglutide'),
            doseMg: Value(((e['doseMg'] as num?) ?? 0.25).toDouble()),
            site: Value((e['site'] as String?) ?? 'abdomen_left'),
            injectedAt: Value(
              DateTime.tryParse((e['injectedAt'] as String?) ?? '') ??
                  DateTime.now(),
            ),
            painLevel: Value((e['painLevel'] as num?)?.toInt()),
            notes: Value((e['notes'] as String?) ?? ''),
          ),
        )
        .toList();

    final symptoms = ((decoded['symptoms'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (s) => SymptomLogsCompanion(
            loggedAt: Value(
              DateTime.tryParse((s['loggedAt'] as String?) ?? '') ??
                  DateTime.now(),
            ),
            nausea: Value(((s['nausea'] as num?) ?? 0).toInt().clamp(0, 3)),
            fatigue: Value(((s['fatigue'] as num?) ?? 0).toInt().clamp(0, 3)),
            constipation: Value(
              ((s['constipation'] as num?) ?? 0).toInt().clamp(0, 3),
            ),
            reflux: Value(((s['reflux'] as num?) ?? 0).toInt().clamp(0, 3)),
            headache: Value(((s['headache'] as num?) ?? 0).toInt().clamp(0, 3)),
            foodNoise: Value(
              ((s['foodNoise'] as num?) ?? 1).toInt().clamp(0, 5),
            ),
            appetite: Value(((s['appetite'] as num?) ?? 2).toInt().clamp(0, 5)),
            notes: Value((s['notes'] as String?) ?? ''),
          ),
        )
        .toList();

    final metrics = ((decoded['metrics'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => BodyMetricsCompanion(
            weight: Value((m['weight'] as num?)?.toDouble()),
            height: Value((m['height'] as num?)?.toDouble()),
            bmi: Value((m['bmi'] as num?)?.toDouble()),
            date: Value(
              DateTime.tryParse((m['date'] as String?) ?? '') ?? DateTime.now(),
            ),
          ),
        )
        .toList();

    final meals = ((decoded['meals'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => MealsCompanion(
            name: Value((m['name'] as String?) ?? 'Meal'),
            calories: Value(((m['calories'] as num?) ?? 0).toInt()),
            protein: Value(((m['protein'] as num?) ?? 0).toDouble()),
            fiber: Value(((m['fiber'] as num?) ?? 0).toDouble()),
            carbs: Value(((m['carbs'] as num?) ?? 0).toDouble()),
            fat: Value(((m['fat'] as num?) ?? 0).toDouble()),
            mealType: Value((m['mealType'] as String?) ?? 'lunch'),
            dateTime_: Value(
              DateTime.tryParse((m['dateTime'] as String?) ?? '') ??
                  DateTime.now(),
            ),
          ),
        )
        .toList();

    final water = ((decoded['water'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (w) => WaterIntakeCompanion(
            amountMl: Value(((w['amountMl'] as num?) ?? 250).toInt()),
            date: Value(
              DateTime.tryParse((w['date'] as String?) ?? '') ?? DateTime.now(),
            ),
          ),
        )
        .toList();

    await _db.restoreAllGlpData(
      injections: injections,
      symptoms: symptoms,
      metrics: metrics,
      mealEntries: meals,
      waterEntries: water,
    );
    await loadAll();
    await _ref.read(mealProvider.notifier).loadToday();
    await _ref.read(waterProvider.notifier).loadToday();
    return injections.length +
        symptoms.length +
        metrics.length +
        meals.length +
        water.length;
  }
}

final glpProvider = StateNotifierProvider<GlpNotifier, GlpState>((ref) {
  final db = ref.watch(databaseProvider);
  return GlpNotifier(db, ref);
});

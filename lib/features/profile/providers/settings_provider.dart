import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../../data/database/app_database.dart';
import '../../../services/notification_service.dart';
import '../../timer/providers/water_provider.dart';

class AppSettings {
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool waterReminders;
  final bool phaseNotifications;
  final bool soundEnabled;
  final bool calmGamification;
  final bool onboardingCompleted;
  final String selectedPlanId;
  final String userName;
  final double? height;
  final double? weight;
  final double? targetWeight;
  final int? age;
  final bool isMale;

  // --- GLP-1 Companion Settings ---
  final String medicationId;
  final String medicationLabel;
  final double currentDoseMg;
  final int shotIntervalDays;
  final int preferredShotWeekday; // 1 = Monday .. 7 = Sunday
  final int shotReminderHour;
  final int shotReminderMinute;
  final int proteinGoalGrams;
  final int fiberGoalGrams;
  final int waterGoalMl;
  final int penDosesRemaining;
  final int penDosesPerPen;
  final bool medicalDisclaimerAccepted;
  final bool showCompanion;

  /// Null means follow the device language.
  final String? locale;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = true,
    this.waterReminders = true,
    this.phaseNotifications = true,
    this.soundEnabled = false,
    this.calmGamification = false,
    this.onboardingCompleted = false,
    this.selectedPlanId = '16_8',
    this.userName = '',
    this.height,
    this.weight,
    this.targetWeight,
    this.age,
    this.isMale = true,
    this.medicationId = 'semaglutide',
    this.medicationLabel = 'Semaglutide',
    this.currentDoseMg = 0.25,
    this.shotIntervalDays = 7,
    this.preferredShotWeekday = DateTime.monday,
    this.shotReminderHour = 9,
    this.shotReminderMinute = 0,
    this.proteinGoalGrams = 100,
    this.fiberGoalGrams = 28,
    this.waterGoalMl = 2500,
    this.penDosesRemaining = 4,
    this.penDosesPerPen = 4,
    this.medicalDisclaimerAccepted = false,
    this.showCompanion = true,
    this.locale,
  });

  GlpMedication get medication => GlpMedication.byId(medicationId);

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? waterReminders,
    bool? phaseNotifications,
    bool? soundEnabled,
    bool? calmGamification,
    bool? onboardingCompleted,
    String? selectedPlanId,
    String? userName,
    double? height,
    double? weight,
    double? targetWeight,
    int? age,
    bool? isMale,
    String? medicationId,
    String? medicationLabel,
    double? currentDoseMg,
    int? shotIntervalDays,
    int? preferredShotWeekday,
    int? shotReminderHour,
    int? shotReminderMinute,
    int? proteinGoalGrams,
    int? fiberGoalGrams,
    int? waterGoalMl,
    int? penDosesRemaining,
    int? penDosesPerPen,
    bool? medicalDisclaimerAccepted,
    bool? showCompanion,
    Object? locale = _unset,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      waterReminders: waterReminders ?? this.waterReminders,
      phaseNotifications: phaseNotifications ?? this.phaseNotifications,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      calmGamification: calmGamification ?? this.calmGamification,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      selectedPlanId: selectedPlanId ?? this.selectedPlanId,
      userName: userName ?? this.userName,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      targetWeight: targetWeight ?? this.targetWeight,
      age: age ?? this.age,
      isMale: isMale ?? this.isMale,
      medicationId: medicationId ?? this.medicationId,
      medicationLabel: medicationLabel ?? this.medicationLabel,
      currentDoseMg: currentDoseMg ?? this.currentDoseMg,
      shotIntervalDays: shotIntervalDays ?? this.shotIntervalDays,
      preferredShotWeekday: preferredShotWeekday ?? this.preferredShotWeekday,
      shotReminderHour: shotReminderHour ?? this.shotReminderHour,
      shotReminderMinute: shotReminderMinute ?? this.shotReminderMinute,
      proteinGoalGrams: proteinGoalGrams ?? this.proteinGoalGrams,
      fiberGoalGrams: fiberGoalGrams ?? this.fiberGoalGrams,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      penDosesRemaining: penDosesRemaining ?? this.penDosesRemaining,
      penDosesPerPen: penDosesPerPen ?? this.penDosesPerPen,
      medicalDisclaimerAccepted:
          medicalDisclaimerAccepted ?? this.medicalDisclaimerAccepted,
      showCompanion: showCompanion ?? this.showCompanion,
      locale: identical(locale, _unset) ? this.locale : locale as String?,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  late final Future<void> ready;

  SettingsNotifier([this._database]) : super(const AppSettings()) {
    ready = _load();
  }

  final AppDatabase Function()? _database;

  /// FastTrack 1.3.x moved name, height, weight, target weight and age out of
  /// preferences into the encrypted settings table as `profile_<key>`.
  Future<Map<String, String>> _legacyProfile() async {
    final database = _database;
    if (database == null) return const {};
    try {
      final db = database();
      return {
        for (final key in const [
          'userName',
          'height',
          'weight',
          'targetWeight',
          'age',
        ])
          if (await db.getSetting('profile_$key') case final value?) key: value,
      };
    } catch (error) {
      debugPrint('Legacy profile unavailable: $error');
      return const {};
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final medId = prefs.getString('glp_medication_id') ?? 'semaglutide';
    final med = GlpMedication.byId(medId);
    final weight = prefs.getDouble('weight');
    state = AppSettings(
      themeMode: ThemeMode.values[(prefs.getInt('themeMode') ?? 0).clamp(0, 2)],
      notificationsEnabled: prefs.getBool('notificationsEnabled') ?? true,
      waterReminders: prefs.getBool('waterReminders') ?? true,
      phaseNotifications: prefs.getBool('phaseNotifications') ?? true,
      soundEnabled: prefs.getBool('sound_enabled') ?? false,
      calmGamification: prefs.getBool('calm_gamification') ?? false,
      onboardingCompleted: prefs.getBool('onboardingCompleted') ?? false,
      selectedPlanId: prefs.getString('selectedPlanId') ?? '16_8',
      userName: prefs.getString('userName') ?? '',
      height: prefs.getDouble('height'),
      weight: weight,
      targetWeight: prefs.getDouble('targetWeight'),
      age: prefs.getInt('age'),
      isMale: prefs.getBool('isMale') ?? true,
      medicationId: medId,
      medicationLabel:
          prefs.getString('glp_medication_label') ?? med.genericName,
      currentDoseMg:
          prefs.getDouble('glp_current_dose_mg') ?? med.presetDosesMg.first,
      shotIntervalDays:
          prefs.getInt('glp_shot_interval_days') ?? med.defaultIntervalDays,
      preferredShotWeekday:
          prefs.getInt('glp_preferred_shot_weekday') ?? DateTime.monday,
      shotReminderHour: prefs.getInt('glp_reminder_hour') ?? 9,
      shotReminderMinute: prefs.getInt('glp_reminder_minute') ?? 0,
      proteinGoalGrams:
          prefs.getInt('glp_protein_goal_g') ??
          GlpPharmacokinetics.recommendedDailyProteinGrams(weight),
      fiberGoalGrams: prefs.getInt('glp_fiber_goal_g') ?? 28,
      waterGoalMl:
          prefs.getInt('glp_water_goal_ml') ??
          GlpPharmacokinetics.recommendedDailyWaterMl(weight),
      penDosesRemaining: prefs.getInt('glp_pen_doses_remaining') ?? 4,
      penDosesPerPen: prefs.getInt('glp_pen_doses_per_pen') ?? 4,
      medicalDisclaimerAccepted:
          prefs.getBool('glp_disclaimer_accepted') ?? false,
      showCompanion: prefs.getBool('glp_show_companion') ?? true,
      locale: prefs.getString('locale'),
    );
    if (prefs.containsKey('weight')) return;
    // After the prefs-backed state is live, so opening (and possibly
    // migrating) the database never delays locale and theme.
    // ponytail: body info returns to plaintext prefs (Lumi's store); move it
    // into the encrypted settings table if that guarantee matters again.
    final legacy = await _legacyProfile();
    if (legacy.isEmpty || !mounted) return;
    double? number(String key) => double.tryParse(legacy[key] ?? '');
    state = state.copyWith(
      userName: state.userName.isEmpty ? legacy['userName'] : null,
      height: state.height ?? number('height'),
      weight: state.weight ?? number('weight'),
      targetWeight: state.targetWeight ?? number('targetWeight'),
      age: state.age ?? number('age')?.toInt(),
    );
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', state.themeMode.index);
    await prefs.setBool('notificationsEnabled', state.notificationsEnabled);
    await prefs.setBool('waterReminders', state.waterReminders);
    await prefs.setBool('phaseNotifications', state.phaseNotifications);
    await prefs.setBool('sound_enabled', state.soundEnabled);
    await prefs.setBool('calm_gamification', state.calmGamification);
    await prefs.setBool('onboardingCompleted', state.onboardingCompleted);
    await prefs.setString('selectedPlanId', state.selectedPlanId);
    await prefs.setString('userName', state.userName);
    if (state.height != null) await prefs.setDouble('height', state.height!);
    if (state.weight != null) await prefs.setDouble('weight', state.weight!);
    if (state.targetWeight != null) {
      await prefs.setDouble('targetWeight', state.targetWeight!);
    }
    if (state.age != null) await prefs.setInt('age', state.age!);
    await prefs.setBool('isMale', state.isMale);
    await prefs.setString('glp_medication_id', state.medicationId);
    await prefs.setString('glp_medication_label', state.medicationLabel);
    await prefs.setDouble('glp_current_dose_mg', state.currentDoseMg);
    await prefs.setInt('glp_shot_interval_days', state.shotIntervalDays);
    await prefs.setInt(
      'glp_preferred_shot_weekday',
      state.preferredShotWeekday,
    );
    await prefs.setInt('glp_reminder_hour', state.shotReminderHour);
    await prefs.setInt('glp_reminder_minute', state.shotReminderMinute);
    await prefs.setInt('glp_protein_goal_g', state.proteinGoalGrams);
    await prefs.setInt('glp_fiber_goal_g', state.fiberGoalGrams);
    await prefs.setInt('glp_water_goal_ml', state.waterGoalMl);
    await prefs.setInt('glp_pen_doses_remaining', state.penDosesRemaining);
    await prefs.setInt('glp_pen_doses_per_pen', state.penDosesPerPen);
    await prefs.setBool(
      'glp_disclaimer_accepted',
      state.medicalDisclaimerAccepted,
    );
    await prefs.setBool('glp_show_companion', state.showCompanion);
    if (state.locale == null) {
      await prefs.remove('locale');
    } else {
      await prefs.setString('locale', state.locale!);
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _save();
  }

  void setNotifications(bool enabled) {
    state = state.copyWith(notificationsEnabled: enabled);
    unawaited(_saveAndRefreshNotifications());
  }

  void setWaterReminders(bool enabled) {
    state = state.copyWith(waterReminders: enabled);
    unawaited(_saveAndRefreshNotifications());
  }

  void setPhaseNotifications(bool enabled) {
    state = state.copyWith(phaseNotifications: enabled);
    unawaited(_saveAndRefreshNotifications());
  }

  void setSoundEnabled(bool enabled) {
    state = state.copyWith(soundEnabled: enabled);
    _save();
  }

  void setCalmGamification(bool enabled) {
    state = state.copyWith(calmGamification: enabled);
    _save();
  }

  void completeOnboarding() {
    state = state.copyWith(onboardingCompleted: true);
    unawaited(_saveAndRefreshNotifications());
  }

  void setSelectedPlan(String planId) {
    state = state.copyWith(selectedPlanId: planId);
    _save();
  }

  void setUserName(String name) {
    state = state.copyWith(userName: name);
    _save();
  }

  void setBodyInfo({
    double? height,
    double? weight,
    double? targetWeight,
    int? age,
    bool? isMale,
  }) {
    state = state.copyWith(
      height: height,
      weight: weight,
      targetWeight: targetWeight,
      age: age,
      isMale: isMale,
    );
    _save();
  }

  Future<void> setGlpPlan({
    bool refreshNotifications = true,
    String? medicationId,
    String? medicationLabel,
    double? currentDoseMg,
    int? shotIntervalDays,
    int? preferredShotWeekday,
    int? shotReminderHour,
    int? shotReminderMinute,
    int? penDosesRemaining,
    int? penDosesPerPen,
  }) {
    final effectivePerPen = penDosesPerPen ?? state.penDosesPerPen;
    final effectiveRemaining =
        penDosesRemaining ??
        (state.penDosesRemaining > effectivePerPen
            ? effectivePerPen
            : state.penDosesRemaining);
    state = state.copyWith(
      medicationId: medicationId,
      medicationLabel: medicationLabel,
      currentDoseMg: currentDoseMg,
      shotIntervalDays: shotIntervalDays,
      preferredShotWeekday: preferredShotWeekday,
      shotReminderHour: shotReminderHour,
      shotReminderMinute: shotReminderMinute,
      penDosesRemaining: effectiveRemaining,
      penDosesPerPen: effectivePerPen,
    );
    return refreshNotifications ? _saveAndRefreshNotifications() : _save();
  }

  void setDailyTargets({
    int? proteinGoalGrams,
    int? fiberGoalGrams,
    int? waterGoalMl,
  }) {
    state = state.copyWith(
      proteinGoalGrams: proteinGoalGrams,
      fiberGoalGrams: fiberGoalGrams,
      waterGoalMl: waterGoalMl,
    );
    _save();
  }

  void decrementPenDose() {
    if (state.penDosesRemaining <= 0) return;
    state = state.copyWith(penDosesRemaining: state.penDosesRemaining - 1);
    _save();
  }

  void startNewPen({int? dosesPerPen}) {
    final total = (dosesPerPen ?? state.penDosesPerPen).clamp(1, 30);
    state = state.copyWith(penDosesPerPen: total, penDosesRemaining: total);
    _save();
  }

  void acceptMedicalDisclaimer() {
    state = state.copyWith(medicalDisclaimerAccepted: true);
    _save();
  }

  void setShowCompanion(bool show) {
    state = state.copyWith(showCompanion: show);
    _save();
  }

  void setLocale(String? locale) {
    state = state.copyWith(locale: locale);
    unawaited(_saveAndRefreshNotifications());
  }

  Future<void> _saveAndRefreshNotifications() async {
    await _save();
    final prefs = await SharedPreferences.getInstance();
    final notifications = NotificationService();
    final locale =
        state.locale ??
        WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag();
    notifications.setLocale(locale);
    if (!state.notificationsEnabled) {
      await notifications.cancelAll();
      return;
    }
    final lastShotMs = prefs.getInt('glp_last_shot_ms');
    final lastShot = lastShotMs != null
        ? ShotRecord(
            id: 0,
            medicationId: state.medicationId,
            doseMg: state.currentDoseMg,
            site: InjectionSite.abdomenLeft,
            injectedAt: DateTime.fromMillisecondsSinceEpoch(lastShotMs),
          )
        : null;
    final nextShot = GlpPharmacokinetics.nextShotTime(
      lastShot: lastShot,
      intervalDays: state.shotIntervalDays,
      preferredWeekday: state.preferredShotWeekday,
      reminderHour: state.shotReminderHour,
      reminderMinute: state.shotReminderMinute,
      now: DateTime.now(),
    );
    await notifications.scheduleGlpShotReminder(
      nextShotTime: nextShot,
      medicationName: state.medicationLabel,
      doseMg: state.currentDoseMg,
      waterReminders: state.waterReminders,
    );
  }
}

const _unset = Object();

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier(() => ref.read(databaseProvider));
});

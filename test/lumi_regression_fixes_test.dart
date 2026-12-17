import 'dart:convert';

import 'package:fasting_app/core/utils/calculations.dart';
import 'package:fasting_app/data/database/app_database.dart';
import 'package:fasting_app/features/glp/providers/glp_backup.dart';
import 'package:fasting_app/features/glp/providers/glp_provider.dart';
import 'package:fasting_app/features/profile/providers/settings_provider.dart';
import 'package:fasting_app/features/water/screens/water_tracker_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WaterTrackerScreen.formatVolume', () {
    test('formats whole liters including multiples of 10 without stripping zeros', () {
      expect(WaterTrackerScreen.formatVolume(750), '750 ml');
      expect(WaterTrackerScreen.formatVolume(1000), '1 L');
      expect(WaterTrackerScreen.formatVolume(1250), '1.25 L');
      expect(WaterTrackerScreen.formatVolume(2500), '2.5 L');
      expect(WaterTrackerScreen.formatVolume(10000), '10 L');
      expect(WaterTrackerScreen.formatVolume(20000), '20 L');
    });
  });

  group('Calculations.calculateBMI', () {
    test('returns 0 instead of Infinity or NaN when height is non-positive', () {
      expect(Calculations.calculateBMI(80, 0), 0);
      expect(Calculations.calculateBMI(80, -170), 0);
      expect(Calculations.calculateBMI(70, 175), closeTo(22.86, 0.01));
    });
  });

  group('GlpBackup timezone skew tolerance', () {
    String backupWithShotTime(DateTime time) {
      final now = DateTime.now();
      return jsonEncode({
        'version': 2,
        'exportedAt': now.toIso8601String(),
        'injections': [
          {
            'medicationId': 'semaglutide',
            'brandLabel': 'Semaglutide',
            'doseMg': 0.5,
            'site': 'abdomen_left',
            'injectedAt': time.toIso8601String(),
            'painLevel': 0,
            'notes': '',
          },
        ],
        'symptoms': const [],
        'metrics': const [],
        'meals': const [],
        'water': const [],
      });
    }

    test('accepts shots within +24h timezone/clock skew', () {
      final nearFuture = DateTime.now().add(const Duration(hours: 6));
      final parsed = GlpBackup.parse(backupWithShotTime(nearFuture));
      expect(parsed.injections.length, 1);
    });

    test('rejects shots more than 24h in the future', () {
      final farFuture = DateTime.now().add(const Duration(hours: 48));
      expect(
        () => GlpBackup.parse(backupWithShotTime(farFuture)),
        throwsFormatException,
      );
    });
  });

  group('GlpState.cycleCorrelation window filter', () {
    test('excludes symptom logs older than since cutoff', () {
      final now = DateTime.now();
      final oldShot = GlpInjection(
        id: 1,
        medicationId: 'semaglutide',
        brandLabel: 'Semaglutide',
        doseMg: 0.5,
        site: 'abdomen_left',
        injectedAt: now.subtract(const Duration(days: 40)),
        painLevel: 0,
        notes: '',
        createdAt: now.subtract(const Duration(days: 40)),
      );
      final recentShot = GlpInjection(
        id: 2,
        medicationId: 'semaglutide',
        brandLabel: 'Semaglutide',
        doseMg: 0.5,
        site: 'abdomen_right',
        injectedAt: now.subtract(const Duration(days: 2)),
        painLevel: 0,
        notes: '',
        createdAt: now.subtract(const Duration(days: 2)),
      );
      final oldSymptom = SymptomLog(
        id: 1,
        loggedAt: now.subtract(const Duration(days: 39)),
        nausea: 3,
        fatigue: 3,
        constipation: 0,
        reflux: 0,
        headache: 0,
        foodNoise: 5,
        appetite: 4,
        notes: '',
        createdAt: now.subtract(const Duration(days: 39)),
      );
      final recentSymptom = SymptomLog(
        id: 2,
        loggedAt: now.subtract(const Duration(days: 1)),
        nausea: 0,
        fatigue: 0,
        constipation: 0,
        reflux: 0,
        headache: 0,
        foodNoise: 1,
        appetite: 2,
        notes: '',
        createdAt: now.subtract(const Duration(days: 1)),
      );
      final state = GlpState(
        injections: [recentShot, oldShot],
        symptoms: [recentSymptom, oldSymptom],
        isLoading: false,
      );

      final week = state.cycleCorrelation(
        7,
        since: now.subtract(const Duration(days: 7)),
      );
      // Day 2 (1 day after shot) should only reflect recentSymptom (foodNoise=1).
      expect(week[1].sampleCount, 1);
      expect(week[1].avgFoodNoise, closeTo(1.0, 0.01));
    });
  });

  group('SettingsNotifier atomic persistence and race safety', () {
    test('mutations before initial _load completes are not overwritten', () async {
      SharedPreferences.setMockInitialValues({'userName': 'OldName'});
      final notifier = SettingsNotifier();
      addTearDown(notifier.dispose);

      notifier.setUserName('FreshName');
      await notifier.ready;

      expect(notifier.state.userName, 'FreshName');
    });

    test('completeGlpOnboarding persists notification permission and flags atomically', () async {
      SharedPreferences.setMockInitialValues({});
      final notifier = SettingsNotifier();
      addTearDown(notifier.dispose);
      await notifier.ready;

      await notifier.completeGlpOnboarding(
        medicationId: 'tirzepatide',
        medicationLabel: 'Tirzepatide',
        currentDoseMg: 2.5,
        shotIntervalDays: 7,
        preferredShotWeekday: DateTime.wednesday,
        shotReminderHour: 8,
        shotReminderMinute: 30,
        penDosesPerPen: 4,
        proteinGoalGrams: 110,
        fiberGoalGrams: 30,
        waterGoalMl: 2800,
        notificationsEnabled: false,
        weight: 84.5,
        targetWeight: 72.0,
        height: 172,
      );

      final prefs = await SharedPreferences.getInstance();
      expect(notifier.state.notificationsEnabled, isFalse);
      expect(notifier.state.onboardingCompleted, isTrue);
      expect(notifier.state.medicalDisclaimerAccepted, isTrue);
      expect(prefs.getBool('notificationsEnabled'), isFalse);
      expect(prefs.getBool('onboardingCompleted'), isTrue);
      expect(prefs.getBool('glp_disclaimer_accepted'), isTrue);
      expect(prefs.getString('glp_medication_id'), 'tirzepatide');
      expect(prefs.getDouble('glp_current_dose_mg'), 2.5);
    });
  });
}

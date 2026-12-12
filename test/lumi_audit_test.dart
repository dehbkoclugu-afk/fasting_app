import 'package:fasting_app/l10n/generated/app_localizations_ar.dart';
import 'dart:convert';
import 'package:fasting_app/l10n/generated/app_localizations_tr.dart';
import 'package:fasting_app/features/timer/providers/water_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fasting_app/data/database/app_database.dart';
import 'package:fasting_app/features/profile/providers/settings_provider.dart';
import 'package:fasting_app/features/glp/providers/glp_provider.dart';
import 'package:fasting_app/core/utils/glp_pharmacokinetics.dart';
import 'package:fasting_app/core/constants/glp_medications.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Latest cycle maximum is at most 100 percent', () {
    final t = DateTime.utc(2026, 1, 29);
    final shots = [
      for (var i = 0; i < 5; i++)
        ShotRecord(
          id: i,
          medicationId: 'semaglutide',
          doseMg: i == 4 ? 0.25 : 2.4,
          site: InjectionSite.values.first,
          injectedAt: t.subtract(Duration(days: 7 * (4 - i))),
        ),
    ];
    final curve = GlpPharmacokinetics.generateCurve(
      shots,
      start: t,
      end: t.add(const Duration(days: 7)),
      points: 10081,
    );
    final peak = curve.reduce((a, b) => a.percent > b.percent ? a : b);

    expect(peak.percent, closeTo(100, 0.01));
  });
  group('Isolated in-memory database', () {
    late AppDatabase db;
    late ProviderContainer scope;
    late GlpNotifier n;
    Future<List<int>> counts() async => [
      (await db.getAllInjections()).length,
      (await db.getAllSymptomLogs()).length,
      (await db.getAllMetrics()).length,
      (await db.getAllMeals()).length,
      (await db.getAllWater()).length,
    ];
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'onboardingCompleted': true,
        'notificationsEnabled': false,
        'glp_medication_id': 'semaglutide',
        'glp_shot_interval_days': 7,
      });
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final old = DateTime.now().subtract(const Duration(days: 90));
      await db.insertInjection(
        GlpInjectionsCompanion(
          medicationId: const Value('semaglutide'),
          brandLabel: const Value('TestOnly'),
          doseMg: const Value(1.0),
          site: const Value('abdomen_left'),
          injectedAt: Value(old),
        ),
      );
      await db.insertSymptomLog(SymptomLogsCompanion(loggedAt: Value(old)));
      await db.insertMetric(
        BodyMetricsCompanion(date: Value(old), weight: const Value(83.0)),
      );
      await db.insertMeal(
        MealsCompanion(
          name: const Value('Test'),
          calories: const Value(200),
          protein: const Value(20.0),
          carbs: const Value(20.0),
          fat: const Value(4.0),
          mealType: const Value('lunch'),
          dateTime_: Value(old),
        ),
      );
      await db.insertWater(
        WaterIntakeCompanion(amountMl: const Value(200), date: Value(old)),
      );
      scope = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      await scope.read(settingsProvider.notifier).ready;
      n = scope.read(glpProvider.notifier);
      await n.loadAll();
      expect(await counts(), [1, 1, 1, 1, 1]);
    });
    tearDown(() async {
      scope.dispose();
      await db.close();
    });
    for (final input in ['{}', '{"version":999}', '{"injections":[{}]}']) {
      test('Malformed restore preserves existing records $input', () async {
        await expectLater(n.importBackupJson(input), throwsFormatException);
        final after = await counts();

        expect(after, [1, 1, 1, 1, 1]);
      });
    }
    Future<Map<String, dynamic>> snapshot() async {
      final data =
          jsonDecode(await n.exportBackupJson()) as Map<String, dynamic>;
      data.remove('exportedAt');
      return data;
    }

    test('Invalid v2 backups leave all five tables untouched', () async {
      final before = await snapshot();
      for (final damage in <void Function(Map<String, dynamic>)>[
        (d) => d['metrics'][0]['weight'] = null,
        (d) => d['meals'][0]['mealType'] = 'unknown',
        (d) => d.remove('metrics'),
        (d) => d['water'][0]['amountMl'] = -1,
        (d) => d['injections'][0]['injectedAt'] = '2026-02-31T10:00:00.000',
        (d) => d['injections'][0]['doseMg'] = 0,
        (d) => d['symptoms'][0]['foodNoise'] = 6,
        (d) => d['meals'][0].remove('protein'),
        (d) => d.values.whereType<List>().forEach((list) => list.clear()),
      ]) {
        final data =
            jsonDecode(await n.exportBackupJson()) as Map<String, dynamic>;
        damage(data);
        await expectLater(
          n.importBackupJson(jsonEncode(data)),
          throwsFormatException,
        );
        expect(await snapshot(), before);
      }
    });
    test('Failure writing the last table rolls back the whole restore', () async {
      final before = await snapshot();
      final data =
          jsonDecode(await n.exportBackupJson()) as Map<String, dynamic>;
      data['meals'].clear();
      data['injections'][0]['notes'] = 'changed';
      await db.customStatement(
        "CREATE TRIGGER fail_water BEFORE INSERT ON ${db.waterIntake.actualTableName} BEGIN SELECT RAISE(ABORT, 'water failed'); END",
      );
      await expectLater(
        n.importBackupJson(jsonEncode(data)),
        throwsA(predicate((e) => e.toString().contains('water failed'))),
      );
      expect(await snapshot(), before);
    });
    test('Arabic summary localizes injection sites and headings', () async {
      final old = (await db.getAllInjections()).single;
      await n.editShot(
        old.copyWith(
          injectedAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      );
      final ar = AppLocalizationsAr();
      final report = await n.buildDoctorSummaryText(
        title: 'ملخص',
        disclaimer: '',
        l10n: ar,
      );
      expect(report, contains(ar.glp_siteAbdomenLeft));
      expect(report, contains(ar.glp_planSettingsTitle));
      expect(report, isNot(contains('abdomen_left')));
    });
    test(
      'Timestamp ties keep the same latest injection after restore',
      () async {
        final old = (await db.getAllInjections()).single;
        await db.insertInjection(
          old
              .toCompanion(false)
              .copyWith(id: const Value.absent(), notes: const Value('latest')),
        );
        final before = await snapshot();
        await n.importBackupJson(await n.exportBackupJson());
        expect(await snapshot(), before);
        expect(scope.read(glpProvider).latestInjection?.notes, 'latest');
      },
    );
    test('Valid backup restores all exported values', () async {
      final before = await snapshot();
      final backup = await n.exportBackupJson();
      await db.insertWater(
        WaterIntakeCompanion(
          amountMl: const Value(100),
          date: Value(DateTime.now()),
        ),
      );
      expect(await n.importBackupJson(backup), 5);
      expect(await snapshot(), before);
    });
    test('Changing the latest medication keeps a custom interval', () async {
      await scope
          .read(settingsProvider.notifier)
          .setGlpPlan(shotIntervalDays: 10, refreshNotifications: false);
      final old = (await db.getAllInjections()).single;
      await n.editShot(
        old.copyWith(medicationId: 'liraglutide', brandLabel: 'TestB'),
      );
      expect(scope.read(settingsProvider).shotIntervalDays, 10);
    });
    test('Edited latest record uses new default plan interval', () async {
      final old = (await db.getAllInjections()).single;
      await n.editShot(
        old.copyWith(medicationId: 'liraglutide', brandLabel: 'TestB'),
      );
      final plan = scope.read(settingsProvider);

      expect(
        plan.shotIntervalDays,
        GlpMedication.liraglutide.defaultIntervalDays,
      );
    });
    test('Empty month is not shown as zero daily protein', () async {
      final report = await n.buildDoctorSummaryText(
        title: 'Özet',
        disclaimer: 'Test',
      );
      expect(report, isNot(contains('Protein: 0 g / day')));
    });
    test('Turkish summary does not expose internal site codes', () async {
      final old = (await db.getAllInjections()).single;
      await n.editShot(
        old.copyWith(
          injectedAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      );
      final report = await n.buildDoctorSummaryText(
        title: 'Doktor özeti',
        l10n: AppLocalizationsTr(),
        disclaimer: 'Test',
      );
      expect(report, contains('TestOnly'));
      expect(report, contains(AppLocalizationsTr().glp_siteAbdomenLeft));
      expect(report, isNot(contains('abdomen_left')));
    });
    test(
      'Source data rejected on invalid date instead of creating an entry today',
      () async {
        final old = (await db.getAllInjections()).single;
        final changed = (await n.exportBackupJson()).replaceFirst(
          old.injectedAt.toIso8601String(),
          'bad-date',
        );
        await expectLater(n.importBackupJson(changed), throwsFormatException);
        final after = (await db.getAllInjections()).single;

        expect(after.injectedAt, old.injectedAt);
      },
    );
    test('30-day summary excludes 90-day-old shots', () async {
      final report = await n.buildDoctorSummaryText(
        title: 'Özet',
        disclaimer: 'Test',
      );

      expect(report, isNot(contains('TestOnly')));
    });
  });
}

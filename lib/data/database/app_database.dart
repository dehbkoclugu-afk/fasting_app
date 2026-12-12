import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'database_encryption.dart';

import 'tables/fasting_sessions.dart';
import 'tables/body_metrics.dart';
import 'tables/meals.dart';
import 'tables/water_intake.dart';
import 'tables/settings.dart';
import 'tables/glp_injections.dart';
import 'tables/symptom_logs.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    FastingSessions,
    BodyMetrics,
    Meals,
    WaterIntake,
    Settings,
    GlpInjections,
    SymptomLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(meals, meals.fiber);
        await m.createTable(glpInjections);
        await m.createTable(symptomLogs);
      }
    },
  );

  // --- GLP-1 Injections ---

  Future<List<GlpInjection>> getAllInjections() {
    return (select(glpInjections)..orderBy([
          (i) => OrderingTerm.desc(i.injectedAt),
          (i) => OrderingTerm.desc(i.id),
        ]))
        .get();
  }

  Future<GlpInjection?> getLatestInjection() {
    return (select(glpInjections)
          ..orderBy([
            (i) => OrderingTerm.desc(i.injectedAt),
            (i) => OrderingTerm.desc(i.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> insertInjection(GlpInjectionsCompanion entry) {
    return into(glpInjections).insert(entry);
  }

  Future<bool> updateInjection(GlpInjection entry) {
    return update(glpInjections).replace(entry);
  }

  Future<int> deleteInjection(int id) {
    return (delete(glpInjections)..where((i) => i.id.equals(id))).go();
  }

  // --- Side Effects & Food Noise Logs ---

  Future<List<SymptomLog>> getAllSymptomLogs() {
    return (select(
      symptomLogs,
    )..orderBy([(s) => OrderingTerm.desc(s.loggedAt)])).get();
  }

  Future<List<SymptomLog>> getSymptomLogsForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(start.year, start.month, start.day + 1);
    return (select(symptomLogs)
          ..where(
            (s) =>
                s.loggedAt.isBiggerOrEqualValue(start) &
                s.loggedAt.isSmallerThanValue(end),
          )
          ..orderBy([(s) => OrderingTerm.desc(s.loggedAt)]))
        .get();
  }

  Future<int> insertSymptomLog(SymptomLogsCompanion entry) {
    return into(symptomLogs).insert(entry);
  }

  Future<bool> updateSymptomLog(SymptomLog entry) {
    return update(symptomLogs).replace(entry);
  }

  Future<int> deleteSymptomLog(int id) {
    return (delete(symptomLogs)..where((s) => s.id.equals(id))).go();
  }

  // --- Legacy Fasting Sessions (retained for seamless v1->v2 SQLite upgrades) ---

  Future<List<FastingSession>> getAllSessions() =>
      select(fastingSessions).get();

  Future<List<FastingSession>> getSessionsInRange(
    DateTime start,
    DateTime end,
  ) {
    return (select(fastingSessions)
          ..where((s) => s.startTime.isBetweenValues(start, end))
          ..orderBy([(s) => OrderingTerm.desc(s.startTime)]))
        .get();
  }

  Future<FastingSession?> getActiveSession() {
    return (select(fastingSessions)
          ..where((s) => s.endTime.isNull())
          ..orderBy([(s) => OrderingTerm.asc(s.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<FastingSession> createOrGetActiveSession(
    FastingSessionsCompanion session,
  ) {
    return transaction(() async {
      final active = await getActiveSession();
      if (active != null) return active;
      final id = await into(fastingSessions).insert(session);
      return (select(
        fastingSessions,
      )..where((s) => s.id.equals(id))).getSingle();
    });
  }

  Future<bool> finalizeActiveSession({
    required int id,
    required DateTime endTime,
    required int actualMinutes,
    required bool completed,
  }) async {
    final changed =
        await (update(
          fastingSessions,
        )..where((s) => s.id.equals(id) & s.endTime.isNull())).write(
          FastingSessionsCompanion(
            endTime: Value(endTime),
            actualMinutes: Value(actualMinutes),
            completed: Value(completed),
          ),
        );
    return changed == 1;
  }

  Future<List<FastingSession>> getCompletedSessions() {
    return (select(fastingSessions)
          ..where((s) => s.completed.equals(true))
          ..orderBy([(s) => OrderingTerm.desc(s.startTime)]))
        .get();
  }

  // --- Body Metrics ---

  Future<List<BodyMetric>> getAllMetrics() {
    return (select(
      bodyMetrics,
    )..orderBy([(m) => OrderingTerm.desc(m.date)])).get();
  }

  Future<BodyMetric?> getLatestMetric() {
    return (select(bodyMetrics)
          ..orderBy([(m) => OrderingTerm.desc(m.date)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> insertMetric(BodyMetricsCompanion metric) {
    return into(bodyMetrics).insert(metric);
  }

  Future<int> deleteMetric(int id) {
    return (delete(bodyMetrics)..where((m) => m.id.equals(id))).go();
  }

  Future<List<BodyMetric>> getWeightHistory() {
    return (select(bodyMetrics)
          ..where((m) => m.weight.isNotNull())
          ..orderBy([(m) => OrderingTerm.asc(m.date)]))
        .get();
  }

  // --- Meals ---

  Future<List<Meal>> getAllMeals() {
    return (select(
      meals,
    )..orderBy([(m) => OrderingTerm.desc(m.dateTime_)])).get();
  }

  Future<List<Meal>> getMealsInRange(DateTime start, DateTime end) {
    return (select(meals)
          ..where(
            (m) =>
                m.dateTime_.isBiggerOrEqualValue(start) &
                m.dateTime_.isSmallerThanValue(end),
          )
          ..orderBy([(m) => OrderingTerm.asc(m.dateTime_)]))
        .get();
  }

  Future<List<Meal>> getMealsForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(start.year, start.month, start.day + 1);
    return getMealsInRange(start, end);
  }

  Future<int> insertMeal(MealsCompanion meal) {
    return into(meals).insert(meal);
  }

  Future<int> deleteMeal(int id) {
    return (delete(meals)..where((m) => m.id.equals(id))).go();
  }

  // --- Water Intake ---

  Future<List<WaterIntakeData>> getAllWater() {
    return (select(
      waterIntake,
    )..orderBy([(w) => OrderingTerm.desc(w.date)])).get();
  }

  Future<List<WaterIntakeData>> getWaterInRange(DateTime start, DateTime end) {
    return (select(waterIntake)..where(
          (w) =>
              w.date.isBiggerOrEqualValue(start) &
              w.date.isSmallerThanValue(end),
        ))
        .get();
  }

  Future<List<WaterIntakeData>> getWaterForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(start.year, start.month, start.day + 1);
    return getWaterInRange(start, end);
  }

  Future<int> insertWater(WaterIntakeCompanion entry) {
    return into(waterIntake).insert(entry);
  }

  Future<int> deleteWater(int id) {
    return (delete(waterIntake)..where((entry) => entry.id.equals(id))).go();
  }

  Stream<int> watchTotalWaterForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(start.year, start.month, start.day + 1);
    return (selectOnly(waterIntake)
          ..addColumns([waterIntake.amountMl.sum()])
          ..where(
            waterIntake.date.isBiggerOrEqualValue(start) &
                waterIntake.date.isSmallerThanValue(end),
          ))
        .map((row) => row.read(waterIntake.amountMl.sum()) ?? 0)
        .watchSingle();
  }

  // --- Settings ---

  Future<String?> getSetting(String key) async {
    final result = await (select(
      settings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return result?.value;
  }

  Future<void> setSetting(String key, String value) {
    return into(settings).insertOnConflictUpdate(
      SettingsCompanion(key: Value(key), value: Value(value)),
    );
  }

  /// Erases every table: shots, symptoms, metrics, meals, water, settings.
  Future<void> deleteAllUserData() {
    return transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }

  /// Replaces GLP-1 user records atomically during local JSON backup restore.
  Future<void> restoreAllGlpData({
    required List<GlpInjectionsCompanion> injections,
    required List<SymptomLogsCompanion> symptoms,
    required List<BodyMetricsCompanion> metrics,
    required List<MealsCompanion> mealEntries,
    required List<WaterIntakeCompanion> waterEntries,
  }) async {
    await transaction(() async {
      await delete(glpInjections).go();
      await delete(symptomLogs).go();
      await delete(bodyMetrics).go();
      await delete(meals).go();
      await delete(waterIntake).go();

      if (injections.isNotEmpty) {
        await batch((b) => b.insertAll(glpInjections, injections));
      }
      if (symptoms.isNotEmpty) {
        await batch((b) => b.insertAll(symptomLogs, symptoms));
      }
      if (metrics.isNotEmpty) {
        await batch((b) => b.insertAll(bodyMetrics, metrics));
      }
      if (mealEntries.isNotEmpty) {
        await batch((b) => b.insertAll(meals, mealEntries));
      }
      if (waterEntries.isNotEmpty) {
        await batch((b) => b.insertAll(waterIntake, waterEntries));
      }
    });
  }
}

Future<File> _databaseFile() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  return File(p.join(dbFolder.path, 'fasting_app.sqlite'));
}

/// FastTrack 1.3.x encrypted this file in place; opening it as plaintext
/// fails for every user upgrading from that version.
/// Removes a database that could not be decrypted after its key was lost.
Future<void> deleteUnreadableDatabaseCopy() async {
  final copy = File(unreadableDatabasePath((await _databaseFile()).path));
  if (copy.existsSync()) copy.deleteSync();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async => openEncryptedDatabase(await _databaseFile()));
}

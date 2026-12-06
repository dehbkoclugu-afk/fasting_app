import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:fasting_app/data/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('GLP-1 injections, symptoms, and meal fiber persist and restore cleanly', () async {
    final now = DateTime(2026, 12, 6, 9, 0);

    final shotId = await db.insertInjection(
      GlpInjectionsCompanion(
        medicationId: const Value('tirzepatide'),
        brandLabel: const Value('Tirzepatide'),
        doseMg: const Value(5.0),
        site: const Value('abdomen_left'),
        injectedAt: Value(now),
        notes: const Value('No discomfort'),
      ),
    );
    expect(shotId, greaterThan(0));

    final shots = await db.getAllInjections();
    expect(shots.length, 1);
    expect(shots.first.doseMg, 5.0);

    await db.insertSymptomLog(
      SymptomLogsCompanion(
        loggedAt: Value(now),
        nausea: const Value(1),
        fatigue: const Value(2),
        foodNoise: const Value(1),
        appetite: const Value(2),
      ),
    );
    final symptoms = await db.getAllSymptomLogs();
    expect(symptoms.length, 1);
    expect(symptoms.first.foodNoise, 1);

    await db.insertMeal(
      MealsCompanion(
        name: const Value('Grilled Chicken & Lentils'),
        calories: const Value(480),
        protein: const Value(44.0),
        fiber: const Value(9.5),
        carbs: const Value(38.0),
        fat: const Value(12.0),
        mealType: const Value('lunch'),
        dateTime_: Value(now),
      ),
    );
    final meals = await db.getMealsForDate(now);
    expect(meals.length, 1);
    expect(meals.first.fiber, 9.5);

    await db.restoreAllGlpData(
      injections: [
        GlpInjectionsCompanion(
          medicationId: const Value('semaglutide'),
          brandLabel: const Value('Semaglutide'),
          doseMg: const Value(1.0),
          site: const Value('thigh_right'),
          injectedAt: Value(now),
        ),
      ],
      symptoms: const [],
      metrics: const [],
      mealEntries: const [],
      waterEntries: const [],
    );

    final afterRestore = await db.getAllInjections();
    expect(afterRestore.length, 1);
    expect(afterRestore.first.medicationId, 'semaglutide');
    expect(await db.getAllSymptomLogs(), isEmpty);
    expect(await db.getAllMeals(), isEmpty);
  });
}

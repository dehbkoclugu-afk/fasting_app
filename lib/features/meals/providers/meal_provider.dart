import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../profile/providers/settings_provider.dart';
import '../../timer/providers/water_provider.dart';

class DailyMealState {
  final List<Meal> meals;
  final int totalCalories;
  final double totalProtein;
  final double totalFiber;
  final double totalCarbs;
  final double totalFat;
  final int calorieGoal;
  final int proteinGoal;
  final int fiberGoal;

  const DailyMealState({
    this.meals = const [],
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalFiber = 0,
    this.totalCarbs = 0,
    this.totalFat = 0,
    this.calorieGoal = 1600,
    this.proteinGoal = 100,
    this.fiberGoal = 28,
  });

  int get remainingCalories => calorieGoal - totalCalories;
  double get proteinProgress =>
      proteinGoal > 0 ? (totalProtein / proteinGoal).clamp(0.0, 1.0) : 0.0;
  double get fiberProgress =>
      fiberGoal > 0 ? (totalFiber / fiberGoal).clamp(0.0, 1.0) : 0.0;
}

class MealNotifier extends StateNotifier<DailyMealState> {
  final AppDatabase _db;

  MealNotifier(
    this._db, {
    int proteinGoal = 100,
    int fiberGoal = 28,
  }) : super(DailyMealState(proteinGoal: proteinGoal, fiberGoal: fiberGoal)) {
    loadToday();
  }

  Future<void> loadToday() async {
    final today = DateTime.now();
    final meals = await _db.getMealsForDate(today);
    if (!mounted) return;

    int totalCal = 0;
    double totalP = 0, totalFib = 0, totalC = 0, totalF = 0;
    for (final meal in meals) {
      totalCal += meal.calories;
      totalP += meal.protein;
      totalFib += meal.fiber;
      totalC += meal.carbs;
      totalF += meal.fat;
    }

    state = DailyMealState(
      meals: meals,
      totalCalories: totalCal,
      totalProtein: totalP,
      totalFiber: totalFib,
      totalCarbs: totalC,
      totalFat: totalF,
      calorieGoal: state.calorieGoal,
      proteinGoal: state.proteinGoal,
      fiberGoal: state.fiberGoal,
    );
  }

  Future<void> addMeal({
    required String name,
    required int calories,
    required double protein,
    required double carbs,
    required double fat,
    double fiber = 0.0,
    required String mealType,
  }) async {
    await _db.insertMeal(
      MealsCompanion(
        name: Value(name),
        calories: Value(calories),
        protein: Value(protein),
        fiber: Value(fiber),
        carbs: Value(carbs),
        fat: Value(fat),
        mealType: Value(mealType),
        dateTime_: Value(DateTime.now()),
      ),
    );
    await loadToday();
  }

  Future<void> removeMeal(int id) async {
    await _db.deleteMeal(id);
    await loadToday();
  }

  void setCalorieGoal(int goal) {
    state = DailyMealState(
      meals: state.meals,
      totalCalories: state.totalCalories,
      totalProtein: state.totalProtein,
      totalFiber: state.totalFiber,
      totalCarbs: state.totalCarbs,
      totalFat: state.totalFat,
      calorieGoal: goal,
      proteinGoal: state.proteinGoal,
      fiberGoal: state.fiberGoal,
    );
  }
}

final mealProvider = StateNotifierProvider<MealNotifier, DailyMealState>((ref) {
  final db = ref.watch(databaseProvider);
  final proteinGoal = ref.watch(
    settingsProvider.select((s) => s.proteinGoalGrams),
  );
  final fiberGoal = ref.watch(settingsProvider.select((s) => s.fiberGoalGrams));
  return MealNotifier(db, proteinGoal: proteinGoal, fiberGoal: fiberGoal);
});

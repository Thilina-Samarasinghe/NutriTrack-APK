import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../models/food.dart';
import '../models/weight_log.dart';
import '../services/database_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  Map<String, double> _dailyTotals = {};
  List<Meal> _todayMeals = [];
  List<WeightLog> _weightLogs = [];
  List<Map<String, dynamic>> _weeklyCalories = [];
  bool _isLoading = false;

  Map<String, double> get dailyTotals => _dailyTotals;
  List<Meal> get todayMeals => _todayMeals;
  List<WeightLog> get weightLogs => _weightLogs;
  List<Map<String, dynamic>> get weeklyCalories => _weeklyCalories;
  bool get isLoading => _isLoading;

  double get todayCalories => _dailyTotals['calories'] ?? 0;
  double get todayProtein => _dailyTotals['protein'] ?? 0;
  double get todayCarbs => _dailyTotals['carbs'] ?? 0;
  double get todayFat => _dailyTotals['fat'] ?? 0;
  double get todayFiber => _dailyTotals['fiber'] ?? 0;

  Future<void> loadDashboard() async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      _dailyTotals = await _dbService.getDailyTotals(now);
      _todayMeals = await _dbService.getMealsForDate(now);
      _weightLogs = await _dbService.getWeightLogs(limit: 30);
      _weeklyCalories = await _dbService.getWeeklyCalories();
    } catch (e) {
      debugPrint('Dashboard load error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logWeight(double weight) async {
    try {
      await _dbService.addWeightLog(weight);
      _weightLogs = await _dbService.getWeightLogs(limit: 30);
      notifyListeners();
    } catch (e) {
      debugPrint('Weight log error: $e');
    }
  }
}

class MealProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  List<Food> _foods = [];
  List<Food> _searchResults = [];
  bool _isLoading = false;

  // Current meal being built
  final List<MealItemEntry> _currentMealItems = [];

  List<Food> get foods => _foods;
  List<Food> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  List<MealItemEntry> get currentMealItems => _currentMealItems;

  double get mealCalories =>
      _currentMealItems.fold(0, (sum, item) => sum + item.calories);
  double get mealProtein =>
      _currentMealItems.fold(0, (sum, item) => sum + item.protein);
  double get mealCarbs =>
      _currentMealItems.fold(0, (sum, item) => sum + item.carbs);
  double get mealFat =>
      _currentMealItems.fold(0, (sum, item) => sum + item.fat);
  double get mealFiber =>
      _currentMealItems.fold(0, (sum, item) => sum + item.fiber);

  Future<void> loadFoods() async {
    _isLoading = true;
    notifyListeners();

    try {
      _foods = await _dbService.getAllFoods();
      _searchResults = _foods;
    } catch (e) {
      debugPrint('Load foods error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void searchFoods(String query) {
    if (query.isEmpty) {
      _searchResults = _foods;
    } else {
      _searchResults = _foods
          .where((f) =>
              f.foodName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void addItemToMeal(Food food, double grams) {
    _currentMealItems.add(MealItemEntry(
      food: food,
      grams: grams,
      calories: food.caloriesForGrams(grams),
      protein: food.proteinForGrams(grams),
      carbs: food.carbsForGrams(grams),
      fat: food.fatForGrams(grams),
      fiber: food.fiberForGrams(grams),
    ));
    notifyListeners();
  }

  void removeItemFromMeal(int index) {
    _currentMealItems.removeAt(index);
    notifyListeners();
  }

  Future<bool> saveMeal(String mealType) async {
    if (_currentMealItems.isEmpty) return false;

    try {
      final mealId = await _dbService.createMeal({
        'date': DateTime.now().toIso8601String().split('T')[0],
        'meal_type': mealType,
        'total_calories': mealCalories,
        'total_protein': mealProtein,
        'total_carbs': mealCarbs,
        'total_fat': mealFat,
        'total_fiber': mealFiber,
      });

      for (final item in _currentMealItems) {
        await _dbService.addMealItem({
          'meal_id': mealId,
          'food_id': item.food.id,
          'quantity_grams': item.grams,
          'calculated_calories': item.calories,
          'calculated_protein': item.protein,
          'calculated_carbs': item.carbs,
          'calculated_fat': item.fat,
          'calculated_fiber': item.fiber,
        });
      }

      _currentMealItems.clear();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Save meal error: $e');
      return false;
    }
  }

  void clearMeal() {
    _currentMealItems.clear();
    notifyListeners();
  }
}

// Helper class for building a meal
class MealItemEntry {
  final Food food;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  MealItemEntry({
    required this.food,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });
}

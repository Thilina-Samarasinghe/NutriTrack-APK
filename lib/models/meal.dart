class Meal {
  final String id;
  final String userId;
  final DateTime date;
  final String? mealType; // breakfast, lunch, dinner, snack
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double totalFiber;
  final List<MealItem>? items;

  Meal({
    required this.id,
    required this.userId,
    required this.date,
    this.mealType,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalFiber,
    this.items,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'].toString(),
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      mealType: json['meal_type'] as String?,
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
      totalProtein: (json['total_protein'] as num?)?.toDouble() ?? 0,
      totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0,
      totalFiber: (json['total_fiber'] as num?)?.toDouble() ?? 0,
      items: json['meal_items'] != null
          ? (json['meal_items'] as List)
              .map((e) => MealItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'meal_type': mealType,
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fat': totalFat,
      'total_fiber': totalFiber,
    };
  }
}

class MealItem {
  final String id;
  final String mealId;
  final String foodId;
  final String? foodName;
  final double quantityGrams;
  final double calculatedCalories;
  final double calculatedProtein;
  final double calculatedCarbs;
  final double calculatedFat;
  final double calculatedFiber;

  MealItem({
    required this.id,
    required this.mealId,
    required this.foodId,
    this.foodName,
    required this.quantityGrams,
    required this.calculatedCalories,
    required this.calculatedProtein,
    required this.calculatedCarbs,
    required this.calculatedFat,
    required this.calculatedFiber,
  });

  factory MealItem.fromJson(Map<String, dynamic> json) {
    return MealItem(
      id: json['id'].toString(),
      mealId: json['meal_id'].toString(),
      foodId: json['food_id'].toString(),
      foodName: json['foods'] != null
          ? (json['foods'] as Map<String, dynamic>)['food_name'] as String?
          : json['food_name'] as String?,
      quantityGrams: (json['quantity_grams'] as num).toDouble(),
      calculatedCalories: (json['calculated_calories'] as num).toDouble(),
      calculatedProtein: (json['calculated_protein'] as num).toDouble(),
      calculatedCarbs: (json['calculated_carbs'] as num).toDouble(),
      calculatedFat: (json['calculated_fat'] as num).toDouble(),
      calculatedFiber: (json['calculated_fiber'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'meal_id': mealId,
      'food_id': foodId,
      'quantity_grams': quantityGrams,
      'calculated_calories': calculatedCalories,
      'calculated_protein': calculatedProtein,
      'calculated_carbs': calculatedCarbs,
      'calculated_fat': calculatedFat,
      'calculated_fiber': calculatedFiber,
    };
  }
}

class Food {
  final String id;
  final String foodName;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double sugarPer100g;
  final String? category;
  final DateTime createdAt;

  Food({
    required this.id,
    required this.foodName,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.fiberPer100g,
    required this.sugarPer100g,
    this.category,
    required this.createdAt,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'].toString(),
      foodName: json['food_name'] as String,
      caloriesPer100g: (json['calories_per_100g'] as num).toDouble(),
      proteinPer100g: (json['protein_per_100g'] as num).toDouble(),
      carbsPer100g: (json['carbs_per_100g'] as num).toDouble(),
      fatPer100g: (json['fat_per_100g'] as num).toDouble(),
      fiberPer100g: (json['fiber_per_100g'] as num).toDouble(),
      sugarPer100g: (json['sugar_per_100g'] as num).toDouble(),
      category: json['category'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'food_name': foodName,
      'calories_per_100g': caloriesPer100g,
      'protein_per_100g': proteinPer100g,
      'carbs_per_100g': carbsPer100g,
      'fat_per_100g': fatPer100g,
      'fiber_per_100g': fiberPer100g,
      'sugar_per_100g': sugarPer100g,
      'category': category,
    };
  }

  // Calculate nutrition for given grams
  double caloriesForGrams(double grams) => caloriesPer100g * grams / 100;
  double proteinForGrams(double grams) => proteinPer100g * grams / 100;
  double carbsForGrams(double grams) => carbsPer100g * grams / 100;
  double fatForGrams(double grams) => fatPer100g * grams / 100;
  double fiberForGrams(double grams) => fiberPer100g * grams / 100;
  double sugarForGrams(double grams) => sugarPer100g * grams / 100;
}

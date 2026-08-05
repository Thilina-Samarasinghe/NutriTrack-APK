/// Scientific Nutrition Calculation Engine (2026 Standard)
/// Based on: WHO, ISSN, ACSM, EFSA guidelines
class NutritionCalculator {
  // ──────────────────────────────────────────
  // BMI Calculation (WHO Standard)
  // ──────────────────────────────────────────
  static double calculateBMI(double weightKg, double heightCm) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  static String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  static String getBMIEmoji(double bmi) {
    if (bmi < 18.5) return '⚠️';
    if (bmi < 25.0) return '✅';
    if (bmi < 30.0) return '⚠️';
    return '🔴';
  }

  // ──────────────────────────────────────────
  // BMR Calculation (Mifflin-St Jeor Equation)
  // ──────────────────────────────────────────
  static double calculateBMR(
      double weightKg, double heightCm, int age, String gender) {
    if (gender.toLowerCase() == 'male') {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    } else {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    }
  }

  // ──────────────────────────────────────────
  // TDEE Calculation
  // ──────────────────────────────────────────
  static double getActivityMultiplier(String activityLevel) {
    switch (activityLevel.toLowerCase()) {
      case 'sedentary':
        return 1.2;
      case 'light':
        return 1.375;
      case 'moderate':
        return 1.55;
      case 'very_active':
        return 1.725;
      case 'athlete':
        return 1.9;
      default:
        return 1.2;
    }
  }

  static double calculateTDEE(double bmr, String activityLevel) {
    return bmr * getActivityMultiplier(activityLevel);
  }

  // ──────────────────────────────────────────
  // Calorie Target based on Goal
  // ──────────────────────────────────────────
  static double calculateCalorieTarget(double tdee, String goal) {
    switch (goal.toLowerCase()) {
      case 'fat_loss':
        return tdee - 400; // Moderate deficit
      case 'muscle_gain':
        return tdee + 350; // Moderate surplus
      case 'maintenance':
      default:
        return tdee;
    }
  }

  // ──────────────────────────────────────────
  // Macronutrient Targets (2026 Evidence-Based)
  // ──────────────────────────────────────────
  static Map<String, double> calculateMacros(
      double calorieTarget, double weightKg, String goal) {
    double proteinGrams;
    double fatCaloriePercent;

    switch (goal.toLowerCase()) {
      case 'fat_loss':
        proteinGrams = weightKg * 2.0; // 1.8-2.2 g/kg
        fatCaloriePercent = 0.25; // 20-30%
        break;
      case 'muscle_gain':
        proteinGrams = weightKg * 1.8; // 1.6-2.2 g/kg
        fatCaloriePercent = 0.25; // 20-30%
        break;
      case 'maintenance':
      default:
        proteinGrams = weightKg * 1.4; // 1.2-1.6 g/kg
        fatCaloriePercent = 0.30; // 25-35%
        break;
    }

    final proteinCalories = proteinGrams * 4;
    final fatCalories = calorieTarget * fatCaloriePercent;
    final fatGrams = fatCalories / 9;
    final carbCalories = calorieTarget - proteinCalories - fatCalories;
    final carbGrams = carbCalories / 4;

    // Fiber: 14g per 1000 kcal
    final fiberGrams = (calorieTarget / 1000) * 14;

    // Water: 35-40 ml per kg body weight
    final waterMl = weightKg * 37.5;

    return {
      'protein': proteinGrams,
      'carbs': carbGrams > 0 ? carbGrams : 0,
      'fat': fatGrams,
      'fiber': fiberGrams,
      'water': waterMl,
    };
  }

  // ──────────────────────────────────────────
  // Full Profile Calculation
  // ──────────────────────────────────────────
  static Map<String, double> calculateFullProfile({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String activityLevel,
    required String goal,
  }) {
    final bmi = calculateBMI(weightKg, heightCm);
    final bmr = calculateBMR(weightKg, heightCm, age, gender);
    final tdee = calculateTDEE(bmr, activityLevel);
    final calorieTarget = calculateCalorieTarget(tdee, goal);
    final macros = calculateMacros(calorieTarget, weightKg, goal);

    return {
      'bmi': bmi,
      'bmr': bmr,
      'tdee': tdee,
      'calorie_target': calorieTarget,
      'protein_target': macros['protein']!,
      'carb_target': macros['carbs']!,
      'fat_target': macros['fat']!,
      'fiber_target': macros['fiber']!,
      'water_target': macros['water']!,
    };
  }

  // ──────────────────────────────────────────
  // Compliance Calculation
  // ──────────────────────────────────────────
  static double calculateCompliance(double consumed, double target) {
    if (target <= 0) return 0;
    final ratio = consumed / target;
    // Cap at 100% for display purposes
    return (ratio * 100).clamp(0, 100);
  }

  // ──────────────────────────────────────────
  // Meal Quality Score (0-100)
  // ──────────────────────────────────────────
  static int calculateMealQualityScore({
    required double calories,
    required double protein,
    required double fiber,
    required double sugar,
    required double fat,
  }) {
    if (calories <= 0) return 0;

    int score = 50; // Base score

    // Protein density: high protein relative to calories is good
    final proteinDensity = (protein * 4) / calories;
    if (proteinDensity >= 0.30) {
      score += 20;
    } else if (proteinDensity >= 0.20) {
      score += 10;
    }

    // Fiber content: higher is better
    final fiberPer1000 = (fiber / calories) * 1000;
    if (fiberPer1000 >= 14) {
      score += 15;
    } else if (fiberPer1000 >= 7) {
      score += 8;
    }

    // Sugar: lower % of calories from sugar is better
    final sugarPercent = (sugar * 4) / calories;
    if (sugarPercent < 0.05) {
      score += 15;
    } else if (sugarPercent < 0.10) {
      score += 8;
    } else {
      score -= 10;
    }

    return score.clamp(0, 100);
  }
}

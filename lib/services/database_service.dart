import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import '../models/food.dart';
import '../models/meal.dart';
import '../models/weight_log.dart';

class DatabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  String get _userId => _client.auth.currentUser!.id;

  // ══════════════════════════════════════════
  //  PROFILE OPERATIONS
  // ══════════════════════════════════════════

  Future<UserProfile?> getProfile() async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', _userId)
        .maybeSingle();
    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  Future<void> createProfile(Map<String, dynamic> data, {String? userId}) async {
    data['id'] = userId ?? _userId;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('profiles').insert(data);
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('profiles').update(data).eq('id', _userId);
  }

  // ══════════════════════════════════════════
  //  FOOD OPERATIONS
  // ══════════════════════════════════════════

  Future<List<Food>> getAllFoods() async {
    final response = await _client
        .from('foods')
        .select()
        .order('food_name', ascending: true);
    return (response as List).map((e) => Food.fromJson(e)).toList();
  }

  Future<List<Food>> searchFoods(String query) async {
    final response = await _client
        .from('foods')
        .select()
        .ilike('food_name', '%$query%')
        .order('food_name', ascending: true);
    return (response as List).map((e) => Food.fromJson(e)).toList();
  }

  Future<void> addFood(Map<String, dynamic> data) async {
    await _client.from('foods').insert(data);
  }

  Future<void> updateFood(String id, Map<String, dynamic> data) async {
    await _client.from('foods').update(data).eq('id', id);
  }

  Future<void> deleteFood(String id) async {
    await _client.from('foods').delete().eq('id', id);
  }

  // ══════════════════════════════════════════
  //  MEAL OPERATIONS
  // ══════════════════════════════════════════

  Future<List<Meal>> getMealsForDate(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await _client
        .from('meals')
        .select('*, meal_items(*, foods(food_name))')
        .eq('user_id', _userId)
        .eq('date', dateStr)
        .order('created_at', ascending: true);
    return (response as List).map((e) => Meal.fromJson(e)).toList();
  }

  Future<Map<String, double>> getDailyTotals(DateTime date) async {
    final meals = await getMealsForDate(date);
    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;
    double totalFiber = 0;

    for (final meal in meals) {
      totalCalories += meal.totalCalories;
      totalProtein += meal.totalProtein;
      totalCarbs += meal.totalCarbs;
      totalFat += meal.totalFat;
      totalFiber += meal.totalFiber;
    }

    return {
      'calories': totalCalories,
      'protein': totalProtein,
      'carbs': totalCarbs,
      'fat': totalFat,
      'fiber': totalFiber,
    };
  }

  Future<String> createMeal(Map<String, dynamic> data) async {
    data['user_id'] = _userId;
    final response =
        await _client.from('meals').insert(data).select('id').single();
    return response['id'].toString();
  }

  Future<void> addMealItem(Map<String, dynamic> data) async {
    await _client.from('meal_items').insert(data);
  }

  Future<void> deleteMeal(String id) async {
    await _client.from('meals').delete().eq('id', id);
  }

  // Get weekly calorie data (last 7 days)
  Future<List<Map<String, dynamic>>> getWeeklyCalories() async {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final response = await _client
        .from('meals')
        .select('date, total_calories')
        .eq('user_id', _userId)
        .gte('date', weekAgo.toIso8601String().split('T')[0])
        .lte('date', now.toIso8601String().split('T')[0])
        .order('date', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  // ══════════════════════════════════════════
  //  WEIGHT TRACKING
  // ══════════════════════════════════════════

  Future<List<WeightLog>> getWeightLogs({int limit = 30}) async {
    final response = await _client
        .from('weight_logs')
        .select()
        .eq('user_id', _userId)
        .order('date', ascending: false)
        .limit(limit);
    return (response as List).map((e) => WeightLog.fromJson(e)).toList();
  }

  Future<void> addWeightLog(double weight) async {
    final dateStr = DateTime.now().toIso8601String().split('T')[0];
    // Upsert to handle same-day updates
    await _client.from('weight_logs').upsert({
      'user_id': _userId,
      'date': dateStr,
      'weight': weight,
    }, onConflict: 'user_id,date');
  }

  // ══════════════════════════════════════════
  //  ADMIN OPERATIONS
  // ══════════════════════════════════════════

  Future<List<UserProfile>> getAllUsers() async {
    final response = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((e) => UserProfile.fromJson(e)).toList();
  }

  Future<void> updateUserStatus(String userId, String status) async {
    await _client
        .from('profiles')
        .update({'status': status}).eq('id', userId);
  }

  Future<Map<String, dynamic>> getSystemStats() async {
    final users = await _client.from('profiles').select('id');
    final meals = await _client.from('meals').select('total_calories');

    double avgCalories = 0;
    if ((meals as List).isNotEmpty) {
      final total = meals.fold<double>(
          0, (sum, m) => sum + ((m['total_calories'] as num?)?.toDouble() ?? 0));
      avgCalories = total / meals.length;
    }

    return {
      'total_users': (users as List).length,
      'total_meals': meals.length,
      'avg_calories': avgCalories,
    };
  }
}

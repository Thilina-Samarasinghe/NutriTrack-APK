import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/food.dart';
import '../services/database_service.dart';

class AdminProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  List<UserProfile> _users = [];
  List<Food> _foods = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;

  List<UserProfile> get users => _users;
  List<Food> get foods => _foods;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;

  Future<void> loadAdminData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _users = await _dbService.getAllUsers();
      _foods = await _dbService.getAllFoods();
      _stats = await _dbService.getSystemStats();
    } catch (e) {
      debugPrint('Admin load error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addFood({
    required String foodName,
    required double calories,
    required double protein,
    required double carbs,
    required double fat,
    required double fiber,
    required double sugar,
    String? category,
  }) async {
    try {
      await _dbService.addFood({
        'food_name': foodName,
        'calories_per_100g': calories,
        'protein_per_100g': protein,
        'carbs_per_100g': carbs,
        'fat_per_100g': fat,
        'fiber_per_100g': fiber,
        'sugar_per_100g': sugar,
        'category': category,
      });
      _foods = await _dbService.getAllFoods();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Add food error: $e');
      return false;
    }
  }

  Future<bool> updateFood(String id, Map<String, dynamic> data) async {
    try {
      await _dbService.updateFood(id, data);
      _foods = await _dbService.getAllFoods();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Update food error: $e');
      return false;
    }
  }

  Future<bool> deleteFood(String id) async {
    try {
      await _dbService.deleteFood(id);
      _foods = await _dbService.getAllFoods();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Delete food error: $e');
      return false;
    }
  }

  Future<void> toggleUserStatus(String userId, String currentStatus) async {
    final newStatus = currentStatus == 'active' ? 'suspended' : 'active';
    await _dbService.updateUserStatus(userId, newStatus);
    await loadAdminData();
  }
}

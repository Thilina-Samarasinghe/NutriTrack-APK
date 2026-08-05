import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/nutrition_calculator.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();

  UserProfile? _profile;
  bool _isLoading = false;
  String? _error;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isAdmin => _profile?.role == 'admin';
  User? get currentUser => _authService.currentUser;

  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _dbService.getProfile();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signIn(email: email, password: password);
      await loadProfile();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String phone,
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required String goal,
    required String activityLevel,
    double? targetWeight,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      
      // Calculate nutrition profile
      final calc = NutritionCalculator.calculateFullProfile(
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        gender: gender,
        activityLevel: activityLevel,
        goal: goal,
      );

      final profileData = {
        'username': username,
        // email is taken from auth.users
        'phone': phone,
        'age': age,
        'gender': gender,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'goal': goal,
        'activity_level': activityLevel,
        'target_weight': targetWeight,
        'bmi': calc['bmi'],
        'bmr': calc['bmr'],
        'tdee': calc['tdee'],
        'calorie_target': calc['calorie_target'],
        'protein_target': calc['protein_target'],
        'carb_target': calc['carb_target'],
        'fat_target': calc['fat_target'],
        'fiber_target': calc['fiber_target'],
        'water_target': calc['water_target'],
      };

      final response = await _authService.signUp(
        email: email, 
        password: password,
        data: profileData,
      );
      
      if (response.user == null) {
        throw const AuthException('Registration failed: No user returned');
      }

      // Profile creation is now handled by SQL Trigger on auth.users insert
      // We don't need to manually create it here.


      await loadProfile();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateWeight(double newWeight) async {
    if (_profile == null) return;

    final calc = NutritionCalculator.calculateFullProfile(
      weightKg: newWeight,
      heightCm: _profile!.heightCm,
      age: _profile!.age,
      gender: _profile!.gender,
      activityLevel: _profile!.activityLevel,
      goal: _profile!.goal,
    );

    await _dbService.updateProfile({
      'weight_kg': newWeight,
      ...calc,
    });

    await _dbService.addWeightLog(newWeight);
    await loadProfile();
  }

  // Update other profile details (Goal, Activity Level, Phone, Password)
  Future<bool> updateProfileData({
    required String goal,
    required String activityLevel,
    required String phone,
    String? password,
    String? username,
    int? age,
    double? heightCm,
    String? gender,
  }) async {
    if (_profile == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Update Password if provided
      if (password != null && password.isNotEmpty) {
        await _authService.updatePassword(password);
      }

      // 2. Recalculate nutrition if physical stats changed
      final newWeight = _profile!.weightKg; // Weight isn't editable here, use existing
      final newHeight = heightCm ?? _profile!.heightCm;
      final newAge = age ?? _profile!.age;
      final newGender = gender ?? _profile!.gender;
      final newGoal = goal;
      final newActivity = activityLevel;

      final calc = NutritionCalculator.calculateFullProfile(
        weightKg: newWeight,
        heightCm: newHeight,
        age: newAge,
        gender: newGender,
        activityLevel: newActivity,
        goal: newGoal,
      );

      // 3. Update DB
      await _dbService.updateProfile({
        'goal': goal,
        'activity_level': activityLevel,
        'phone': phone,
        'username': username ?? _profile!.username,
        'age': newAge,
        'height_cm': newHeight,
        'gender': newGender,
        ...calc, // Apply new nutrition targets
      });

      await loadProfile();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _profile = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

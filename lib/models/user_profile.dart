class UserProfile {
  final String id;
  final String username;
  final String email;
  final String? phone;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final String goal;
  final String activityLevel;
  final double? targetWeight;
  final double bmi;
  final double bmr;
  final double tdee;
  final double calorieTarget;
  final double proteinTarget;
  final double carbTarget;
  final double fatTarget;
  final double fiberTarget;
  final double waterTarget;
  final String role;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.phone,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    required this.activityLevel,
    this.targetWeight,
    required this.bmi,
    required this.bmr,
    required this.tdee,
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbTarget,
    required this.fatTarget,
    required this.fiberTarget,
    required this.waterTarget,
    this.role = 'user',
    this.status = 'active',
    required this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    try {
      return UserProfile(
        id: json['id'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String?,
        age: (json['age'] as num).toInt(),
        gender: json['gender'] as String,
        heightCm: (json['height_cm'] as num).toDouble(),
        weightKg: (json['weight_kg'] as num).toDouble(),
        goal: json['goal'] as String,
        activityLevel: json['activity_level'] as String,
        targetWeight: json['target_weight'] != null
            ? (json['target_weight'] as num).toDouble()
            : null,
        bmi: (json['bmi'] as num?)?.toDouble() ?? 0,
        bmr: (json['bmr'] as num?)?.toDouble() ?? 0,
        tdee: (json['tdee'] as num?)?.toDouble() ?? 0,
        calorieTarget: (json['calorie_target'] as num?)?.toDouble() ?? 0,
        proteinTarget: (json['protein_target'] as num?)?.toDouble() ?? 0,
        carbTarget: (json['carb_target'] as num?)?.toDouble() ?? 0,
        fatTarget: (json['fat_target'] as num?)?.toDouble() ?? 0,
        fiberTarget: (json['fiber_target'] as num?)?.toDouble() ?? 0,
        waterTarget: (json['water_target'] as num?)?.toDouble() ?? 0,
        role: json['role'] as String? ?? 'user',
        status: json['status'] as String? ?? 'active',
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : null,
      );
    } catch (e, stack) {
      print('Error parsing UserProfile: $e');
      print('JSON: $json');
      print(stack);
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'age': age,
      'gender': gender,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'goal': goal,
      'activity_level': activityLevel,
      'target_weight': targetWeight,
      'bmi': bmi,
      'bmr': bmr,
      'tdee': tdee,
      'calorie_target': calorieTarget,
      'protein_target': proteinTarget,
      'carb_target': carbTarget,
      'fat_target': fatTarget,
      'fiber_target': fiberTarget,
      'water_target': waterTarget,
      'role': role,
      'status': status,
    };
  }

  UserProfile copyWith({
    String? username,
    String? phone,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
    String? goal,
    String? activityLevel,
    double? targetWeight,
    double? bmi,
    double? bmr,
    double? tdee,
    double? calorieTarget,
    double? proteinTarget,
    double? carbTarget,
    double? fatTarget,
    double? fiberTarget,
    double? waterTarget,
    String? role,
    String? status,
  }) {
    return UserProfile(
      id: id,
      username: username ?? this.username,
      email: email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goal: goal ?? this.goal,
      activityLevel: activityLevel ?? this.activityLevel,
      targetWeight: targetWeight ?? this.targetWeight,
      bmi: bmi ?? this.bmi,
      bmr: bmr ?? this.bmr,
      tdee: tdee ?? this.tdee,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      proteinTarget: proteinTarget ?? this.proteinTarget,
      carbTarget: carbTarget ?? this.carbTarget,
      fatTarget: fatTarget ?? this.fatTarget,
      fiberTarget: fiberTarget ?? this.fiberTarget,
      waterTarget: waterTarget ?? this.waterTarget,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

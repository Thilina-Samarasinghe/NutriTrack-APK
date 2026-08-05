import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../services/nutrition_calculator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, DashboardProvider>(
      builder: (context, auth, dashboard, _) {
        final profile = auth.profile;
        if (auth.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.error_outline, color: AppTheme.errorRed, size: 48),
                   const SizedBox(height: 16),
                   Text('Error loading profile', style: Theme.of(context).textTheme.titleLarge),
                   const SizedBox(height: 8),
                   Text(
                     auth.error!, 
                     style: const TextStyle(color: AppTheme.textSecondary),
                     textAlign: TextAlign.center,
                   ),
                   const SizedBox(height: 24),
                   ElevatedButton(
                     onPressed: () => auth.loadProfile(),
                     child: const Text('Retry'),
                   ),
                ],
              ),
            ),
          );
        }
        
        if (profile == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          color: AppTheme.primaryGreen,
          onRefresh: () async {
            await dashboard.loadDashboard();
            await auth.loadProfile();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                Text(
                  'Hello, ${profile.username.split(' ').first} 👋',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Track your nutrition journey',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),

                // BMI Card
                _bmiCard(profile.bmi),
                const SizedBox(height: 16),

                // Calorie Progress Card
                _calorieCard(
                  consumed: dashboard.todayCalories,
                  target: profile.calorieTarget,
                ),
                const SizedBox(height: 16),

                // Macro Progress Cards
                Text('Macronutrients',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _macroCard(
                        'Protein',
                        dashboard.todayProtein,
                        profile.proteinTarget,
                        AppTheme.proteinBlue,
                        Icons.egg_outlined,
                        'g',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _macroCard(
                        'Carbs',
                        dashboard.todayCarbs,
                        profile.carbTarget,
                        AppTheme.carbsAmber,
                        Icons.grain,
                        'g',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _macroCard(
                        'Fat',
                        dashboard.todayFat,
                        profile.fatTarget,
                        AppTheme.fatPink,
                        Icons.water_drop_outlined,
                        'g',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Fiber & Water Row
                Row(
                  children: [
                    Expanded(
                      child: _infoTile(
                        'Fiber',
                        '${dashboard.todayFiber.toStringAsFixed(0)}/${profile.fiberTarget.toStringAsFixed(0)}g',
                        Icons.grass,
                        AppTheme.fiberGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoTile(
                        'Water Target',
                        '${(profile.waterTarget / 1000).toStringAsFixed(1)}L',
                        Icons.water_drop,
                        AppTheme.waterBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Quick Stats Row
                Row(
                  children: [
                    Expanded(
                      child: _infoTile(
                        'BMR',
                        '${profile.bmr.toStringAsFixed(0)} kcal',
                        Icons.local_fire_department,
                        AppTheme.caloriesOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoTile(
                        'TDEE',
                        '${profile.tdee.toStringAsFixed(0)} kcal',
                        Icons.flash_on,
                        AppTheme.carbsAmber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Today's Meals
                if (dashboard.todayMeals.isNotEmpty) ...[
                  Text("Today's Meals",
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ...dashboard.todayMeals.map((meal) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.primaryGreen.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.restaurant,
                                  color: AppTheme.primaryGreen, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (meal.mealType ?? 'Meal')
                                        .replaceFirst(
                                            meal.mealType?[0] ?? '',
                                            meal.mealType?[0].toUpperCase() ??
                                                ''),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${meal.totalCalories.toStringAsFixed(0)} kcal • P: ${meal.totalProtein.toStringAsFixed(0)}g',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              meal.totalCalories.toStringAsFixed(0),
                              style: const TextStyle(
                                color: AppTheme.caloriesOrange,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const Text(' kcal',
                                style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bmiCard(double bmi) {
    final category = NutritionCalculator.getBMICategory(bmi);
    final emoji = NutritionCalculator.getBMIEmoji(bmi);

    Color categoryColor;
    switch (category) {
      case 'Normal':
        categoryColor = AppTheme.successGreen;
        break;
      case 'Underweight':
        categoryColor = AppTheme.waterBlue;
        break;
      case 'Overweight':
        categoryColor = AppTheme.carbsAmber;
        break;
      default:
        categoryColor = AppTheme.errorRed;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF1E2040)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: categoryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BMI Score',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      bmi.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        'kg/m²',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$emoji $category',
                    style: TextStyle(
                      color: categoryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // BMI visual gauge
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: (bmi / 40).clamp(0, 1),
                    strokeWidth: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    color: categoryColor,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Icon(Icons.monitor_heart_outlined,
                    color: categoryColor, size: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _calorieCard({required double consumed, required double target}) {
    final remaining = target - consumed;
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;
    final compliance =
        NutritionCalculator.calculateCompliance(consumed, target);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1A0A), Color(0xFF201A10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppTheme.caloriesOrange.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Daily Calories',
                  style: Theme.of(context).textTheme.titleMedium),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.caloriesOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${compliance.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: AppTheme.caloriesOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _calorieInfo('Consumed', consumed, AppTheme.caloriesOrange),
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.caloriesOrange.withValues(alpha: 0.3),
                    width: 3,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 5,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        color: AppTheme.caloriesOrange,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.caloriesOrange,
                      ),
                    ),
                  ],
                ),
              ),
              _calorieInfo('Remaining', remaining > 0 ? remaining : 0,
                  AppTheme.accentTeal),
            ],
          ),
          const SizedBox(height: 14),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              color: AppTheme.caloriesOrange,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${consumed.toStringAsFixed(0)} kcal',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
              Text('${target.toStringAsFixed(0)} kcal',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calorieInfo(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(0),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _macroCard(String label, double consumed, double target, Color color,
      IconData icon, String unit) {
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${consumed.toStringAsFixed(0)}/${target.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
          ),
          Text(unit,
              style: const TextStyle(
                  fontSize: 9, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _infoTile(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 11)),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

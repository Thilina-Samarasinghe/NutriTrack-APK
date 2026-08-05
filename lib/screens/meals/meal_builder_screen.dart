import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/dashboard_provider.dart';

class MealBuilderScreen extends StatefulWidget {
  const MealBuilderScreen({super.key});

  @override
  State<MealBuilderScreen> createState() => _MealBuilderScreenState();
}

class _MealBuilderScreenState extends State<MealBuilderScreen> {
  final _searchCtrl = TextEditingController();
  final _gramsCtrl = TextEditingController(text: '100');
  String _selectedMealType = 'breakfast';

  final _mealTypes = [
    {'value': 'breakfast', 'icon': Icons.wb_sunny_outlined, 'label': 'Breakfast'},
    {'value': 'lunch', 'icon': Icons.restaurant, 'label': 'Lunch'},
    {'value': 'dinner', 'icon': Icons.nightlight_outlined, 'label': 'Dinner'},
    {'value': 'snack', 'icon': Icons.cookie_outlined, 'label': 'Snack'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealProvider>().loadFoods();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _gramsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MealProvider>(
      builder: (context, mealProvider, _) {
        return Column(
          children: [
            // Meal type selector
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _mealTypes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final type = _mealTypes[i];
                    final selected =
                        _selectedMealType == type['value'];
                    return GestureDetector(
                      onTap: () => setState(
                          () => _selectedMealType = type['value'] as String),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.primaryGreen
                              : AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AppTheme.primaryGreen
                                : Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(type['icon'] as IconData,
                                size: 18,
                                color: selected
                                    ? Colors.white
                                    : AppTheme.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              type['label'] as String,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white),
                onChanged: (q) => mealProvider.searchFoods(q),
                decoration: InputDecoration(
                  hintText: 'Search Sri Lankan foods...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _searchCtrl.clear();
                            mealProvider.searchFoods('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Current meal summary (if items added)
            if (mealProvider.currentMealItems.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A2A1A), Color(0xFF1A2520)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Meal Total (${mealProvider.currentMealItems.length} items)',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => mealProvider.clearMeal(),
                              child: const Text('Clear',
                                  style: TextStyle(color: AppTheme.errorRed)),
                            ),
                            const SizedBox(width: 4),
                            ElevatedButton(
                              onPressed: () async {
                                final saved = await mealProvider
                                    .saveMeal(_selectedMealType);
                                if (!context.mounted) return;
                                if (saved) {
                                  context
                                      .read<DashboardProvider>()
                                      .loadDashboard();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content:
                                          const Text('Meal saved successfully!'),
                                      backgroundColor: AppTheme.successGreen,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                minimumSize: const Size(0, 36),
                              ),
                              child: const Text('Save Meal',
                                  style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _mealStat('Calories',
                            mealProvider.mealCalories.toStringAsFixed(0),
                            AppTheme.caloriesOrange),
                        _mealStat('Protein',
                            '${mealProvider.mealProtein.toStringAsFixed(0)}g',
                            AppTheme.proteinBlue),
                        _mealStat('Carbs',
                            '${mealProvider.mealCarbs.toStringAsFixed(0)}g',
                            AppTheme.carbsAmber),
                        _mealStat('Fat',
                            '${mealProvider.mealFat.toStringAsFixed(0)}g',
                            AppTheme.fatPink),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // List added items
                    ...mealProvider.currentMealItems.asMap().entries.map((e) {
                      final idx = e.key;
                      final item = e.value;
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.food.foodName} (${item.grams.toStringAsFixed(0)}g)',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            Text(
                                '${item.calories.toStringAsFixed(0)} kcal',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary)),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () =>
                                  mealProvider.removeItemFromMeal(idx),
                              child: const Icon(Icons.close,
                                  size: 16, color: AppTheme.errorRed),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // Food list
            Expanded(
              child: mealProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : mealProvider.searchResults.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.restaurant_menu,
                                  size: 64,
                                  color: Colors.white.withValues(alpha: 0.1)),
                              const SizedBox(height: 16),
                              Text('No foods found',
                                  style:
                                      Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: mealProvider.searchResults.length,
                          itemBuilder: (context, i) {
                            final food = mealProvider.searchResults[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.cardDark,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.05)),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.restaurant,
                                      color: AppTheme.primaryGreen, size: 22),
                                ),
                                title: Text(food.foodName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14)),
                                subtitle: Text(
                                  '${food.caloriesPer100g.toStringAsFixed(0)} kcal • P: ${food.proteinPer100g.toStringAsFixed(0)}g • C: ${food.carbsPer100g.toStringAsFixed(0)}g • F: ${food.fatPer100g.toStringAsFixed(0)}g  /100g',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: AppTheme.primaryGreen),
                                  onPressed: () =>
                                      _showAddDialog(context, food, mealProvider),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }

  void _showAddDialog(
      BuildContext context, dynamic food, MealProvider mealProvider) {
    _gramsCtrl.text = '100';
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setBottomState) {
            final grams = double.tryParse(_gramsCtrl.text) ?? 100;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(food.foodName,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _gramsCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    onChanged: (_) => setBottomState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Enter grams',
                      prefixIcon: Icon(Icons.scale),
                      suffixText: 'grams',
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Live calculation
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _calcItem('Cal',
                            food.caloriesForGrams(grams).toStringAsFixed(0),
                            AppTheme.caloriesOrange),
                        _calcItem('Pro',
                            '${food.proteinForGrams(grams).toStringAsFixed(1)}g',
                            AppTheme.proteinBlue),
                        _calcItem('Carb',
                            '${food.carbsForGrams(grams).toStringAsFixed(1)}g',
                            AppTheme.carbsAmber),
                        _calcItem('Fat',
                            '${food.fatForGrams(grams).toStringAsFixed(1)}g',
                            AppTheme.fatPink),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final g = double.tryParse(_gramsCtrl.text);
                        if (g == null || g <= 0) return;
                        mealProvider.addItemToMeal(food, g);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add to Meal'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _calcItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 2),
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _mealStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 14)),
        Text(label,
            style:
                const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }
}

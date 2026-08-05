import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadAdminData();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppTheme.primaryGreen,
          labelColor: AppTheme.primaryGreen,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'Stats'),
            Tab(text: 'Foods'),
            Tab(text: 'Users'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _statsTab(),
          _foodsTab(),
          _usersTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFoodDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _statsTab() {
    return Consumer<AdminProvider>(
      builder: (context, admin, _) {
        final stats = admin.stats;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Total Users',
                      '${stats['total_users'] ?? 0}',
                      Icons.people_outline,
                      AppTheme.proteinBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'Total Meals',
                      '${stats['total_meals'] ?? 0}',
                      Icons.restaurant_menu,
                      AppTheme.caloriesOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Avg Calories',
                      ((stats['avg_calories'] as num?)?.toDouble() ?? 0).toStringAsFixed(0),
                      Icons.local_fire_department,
                      AppTheme.fatPink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'Foods in DB',
                      '${admin.foods.length}',
                      Icons.fastfood,
                      AppTheme.accentTeal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(value,
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: color)),
          const SizedBox(height: 4),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _foodsTab() {
    return Consumer<AdminProvider>(
      builder: (context, admin, _) {
        if (admin.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: admin.foods.length,
          itemBuilder: (context, i) {
            final food = admin.foods[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 4),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.restaurant,
                      color: AppTheme.primaryGreen, size: 20),
                ),
                title: Text(food.foodName,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500)),
                subtitle: Text(
                  '${food.caloriesPer100g.toStringAsFixed(0)} kcal | P: ${food.proteinPer100g.toStringAsFixed(0)}g | C: ${food.carbsPer100g.toStringAsFixed(0)}g | F: ${food.fatPer100g.toStringAsFixed(0)}g',
                  style: const TextStyle(
                      fontSize: 10, color: AppTheme.textSecondary),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppTheme.errorRed, size: 20),
                  onPressed: () => _confirmDelete(food.id, food.foodName),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _usersTab() {
    return Consumer<AdminProvider>(
      builder: (context, admin, _) {
        if (admin.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: admin.users.length,
          itemBuilder: (context, i) {
            final user = admin.users[i];
            final isActive = user.status == 'active';
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 4),
                leading: CircleAvatar(
                  backgroundColor: isActive
                      ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                      : AppTheme.errorRed.withValues(alpha: 0.15),
                  child: Text(
                    user.username.isNotEmpty
                        ? user.username[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                        color:
                            isActive ? AppTheme.primaryGreen : AppTheme.errorRed,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                title: Text(user.username,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500)),
                subtitle: Text(user.email,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                trailing: Switch(
                  value: isActive,
                  activeThumbColor: AppTheme.primaryGreen,
                  onChanged: (_) =>
                      admin.toggleUserStatus(user.id, user.status),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Food'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AdminProvider>().deleteFood(id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete',
                style: TextStyle(color: AppTheme.errorRed)),
          ),
        ],
      ),
    );
  }

  void _showAddFoodDialog() {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final proCtrl = TextEditingController();
    final carbCtrl = TextEditingController();
    final fatCtrl = TextEditingController();
    final fiberCtrl = TextEditingController();
    final sugarCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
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
                Text('Add New Food',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Values per 100g',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                _field(nameCtrl, 'Food Name', Icons.restaurant),
                _field(calCtrl, 'Calories (kcal)', Icons.local_fire_department,
                    isNum: true),
                _field(proCtrl, 'Protein (g)', Icons.egg_outlined,
                    isNum: true),
                _field(carbCtrl, 'Carbs (g)', Icons.grain, isNum: true),
                _field(fatCtrl, 'Fat (g)', Icons.water_drop_outlined,
                    isNum: true),
                _field(fiberCtrl, 'Fiber (g)', Icons.grass, isNum: true),
                _field(sugarCtrl, 'Sugar (g)', Icons.cookie_outlined,
                    isNum: true),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty) return;
                      final ok =
                          await context.read<AdminProvider>().addFood(
                                foodName: nameCtrl.text,
                                calories:
                                    double.tryParse(calCtrl.text) ?? 0,
                                protein:
                                    double.tryParse(proCtrl.text) ?? 0,
                                carbs:
                                    double.tryParse(carbCtrl.text) ?? 0,
                                fat: double.tryParse(fatCtrl.text) ?? 0,
                                fiber:
                                    double.tryParse(fiberCtrl.text) ?? 0,
                                sugar:
                                    double.tryParse(sugarCtrl.text) ?? 0,
                              );
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Food added!'),
                            backgroundColor: AppTheme.successGreen,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Food'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _field(TextEditingController ctrl, String hint, IconData icon,
      {bool isNum = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        keyboardType: isNum
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

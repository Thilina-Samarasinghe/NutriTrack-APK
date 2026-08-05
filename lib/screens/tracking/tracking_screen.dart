import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../services/nutrition_calculator.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textSecondary,
              labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Daily'),
                Tab(text: 'Weekly'),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _dailyView(),
              _weeklyView(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dailyView() {
    return Consumer2<AuthProvider, DashboardProvider>(
      builder: (context, auth, dashboard, _) {
        final profile = auth.profile;
        if (profile == null) return const SizedBox();

        final cals = dashboard.todayCalories;
        final protein = dashboard.todayProtein;
        final carbs = dashboard.todayCarbs;
        final fat = dashboard.todayFat;

        final calCompliance =
            NutritionCalculator.calculateCompliance(cals, profile.calorieTarget);
        final proCompliance = NutritionCalculator.calculateCompliance(
            protein, profile.proteinTarget);
        final carbCompliance =
            NutritionCalculator.calculateCompliance(carbs, profile.carbTarget);
        final fatCompliance =
            NutritionCalculator.calculateCompliance(fat, profile.fatTarget);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // Macro pie chart
              Text('Macro Distribution',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: (protein + carbs + fat) > 0
                          ? PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 36,
                                sections: [
                                  PieChartSectionData(
                                    color: AppTheme.proteinBlue,
                                    value: protein * 4,
                                    title: 'Pro',
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white),
                                  ),
                                  PieChartSectionData(
                                    color: AppTheme.carbsAmber,
                                    value: carbs * 4,
                                    title: 'Carb',
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white),
                                  ),
                                  PieChartSectionData(
                                    color: AppTheme.fatPink,
                                    value: fat * 9,
                                    title: 'Fat',
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                            )
                          : Center(
                              child: Text('No data yet',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium),
                            ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _legendItem('Protein', '${protein.toStringAsFixed(0)}g',
                            AppTheme.proteinBlue),
                        const SizedBox(height: 10),
                        _legendItem('Carbs', '${carbs.toStringAsFixed(0)}g',
                            AppTheme.carbsAmber),
                        const SizedBox(height: 10),
                        _legendItem('Fat', '${fat.toStringAsFixed(0)}g',
                            AppTheme.fatPink),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Compliance bars
              Text('Daily Compliance',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _complianceBar('Calories', calCompliance, AppTheme.caloriesOrange),
              _complianceBar('Protein', proCompliance, AppTheme.proteinBlue),
              _complianceBar('Carbs', carbCompliance, AppTheme.carbsAmber),
              _complianceBar('Fat', fatCompliance, AppTheme.fatPink),

              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  Widget _weeklyView() {
    return Consumer<DashboardProvider>(
      builder: (context, dashboard, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Weekly calorie bar chart
              Text('Weekly Calories',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: dashboard.weeklyCalories.isEmpty
                    ? Center(
                        child: Text('No data yet',
                            style: Theme.of(context).textTheme.bodyMedium))
                    : BarChart(
                        BarChartData(
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final idx = value.toInt();
                                  if (idx >= 0 &&
                                      idx <
                                          dashboard.weeklyCalories.length) {
                                    final date = dashboard
                                        .weeklyCalories[idx]['date']
                                        .toString();
                                    return Text(
                                      date.substring(8, 10),
                                      style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 10),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          barGroups: _buildBarGroups(dashboard.weeklyCalories),
                        ),
                      ),
              ),
              const SizedBox(height: 20),

              // Weight trend
              Text('Weight Trend',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: dashboard.weightLogs.isEmpty
                    ? Center(
                        child: Text('No weight data',
                            style: Theme.of(context).textTheme.bodyMedium))
                    : LineChart(
                        LineChartData(
                          borderData: FlBorderData(show: false),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: Colors.white.withValues(alpha: 0.05),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: const FlTitlesData(
                            leftTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _buildWeightSpots(dashboard.weightLogs),
                              isCurved: true,
                              color: AppTheme.accentTeal,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, bar, idx) =>
                                    FlDotCirclePainter(
                                  radius: 4,
                                  color: AppTheme.accentTeal,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color:
                                    AppTheme.accentTeal.withValues(alpha: 0.08),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  List<BarChartGroupData> _buildBarGroups(
      List<Map<String, dynamic>> weeklyData) {
    // Aggregate calories per date
    final Map<String, double> dateCalories = {};
    for (final entry in weeklyData) {
      final date = entry['date'].toString();
      dateCalories[date] =
          (dateCalories[date] ?? 0) + ((entry['total_calories'] as num?)?.toDouble() ?? 0);
    }

    final entries = dateCalories.entries.toList();
    return entries.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.value,
            width: 16,
            color: AppTheme.caloriesOrange,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: 3000,
              color: Colors.white.withValues(alpha: 0.03),
            ),
          ),
        ],
      );
    }).toList();
  }

  List<FlSpot> _buildWeightSpots(List weightLogs) {
    final reversed = weightLogs.reversed.toList();
    return reversed.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.weight);
    }).toList();
  }

  Widget _legendItem(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _complianceBar(String label, double percent, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 13)),
              Text('${percent.toStringAsFixed(0)}%',
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

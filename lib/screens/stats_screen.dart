import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/meal_log.dart';
import '../services/database_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  DateTime _weekStart = DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
  List<DailyStats> _weeklyStats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    final weekEnd = _weekStart.add(const Duration(days: 6));
    final meals = await DatabaseService.instance.getMealLogsForDateRange(_weekStart, weekEnd);

    // Group meals by day
    final Map<String, List<MealLog>> mealsByDay = {};
    for (var meal in meals) {
      final dateKey = meal.date.toIso8601String().split('T')[0];
      mealsByDay.putIfAbsent(dateKey, () => []);
      mealsByDay[dateKey]!.add(meal);
    }

    // Calculate daily stats
    final List<DailyStats> stats = [];
    for (int i = 0; i < 7; i++) {
      final date = _weekStart.add(Duration(days: i));
      final dateKey = date.toIso8601String().split('T')[0];
      final dayMeals = mealsByDay[dateKey] ?? [];

      double totalCalories = 0;
      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFats = 0;
      double totalFiber = 0;

      for (var meal in dayMeals) {
        totalCalories += meal.nutrition.calories;
        totalProtein += meal.nutrition.protein;
        totalCarbs += meal.nutrition.carbs;
        totalFats += meal.nutrition.fats;
        totalFiber += meal.nutrition.fiber;
      }

      stats.add(DailyStats(
        date: date,
        calories: totalCalories,
        protein: totalProtein,
        carbs: totalCarbs,
        fats: totalFats,
        fiber: totalFiber,
      ));
    }

    setState(() {
      _weeklyStats = stats;
      _isLoading = false;
    });
  }

  void _previousWeek() {
    setState(() {
      _weekStart = _weekStart.subtract(const Duration(days: 7));
    });
    _loadStats();
  }

  void _nextWeek() {
    setState(() {
      _weekStart = _weekStart.add(const Duration(days: 7));
    });
    _loadStats();
  }

  double _getWeeklyAverage(String metric) {
    if (_weeklyStats.isEmpty) return 0;

    double total = 0;
    for (var stat in _weeklyStats) {
      switch (metric) {
        case 'calories':
          total += stat.calories;
          break;
        case 'protein':
          total += stat.protein;
          break;
        case 'carbs':
          total += stat.carbs;
          break;
        case 'fats':
          total += stat.fats;
          break;
        case 'fiber':
          total += stat.fiber;
          break;
      }
    }
    return total / 7;
  }

  @override
  Widget build(BuildContext context) {
    final weekEnd = _weekStart.add(const Duration(days: 6));
    final avgCalories = _getWeeklyAverage('calories');
    final avgProtein = _getWeeklyAverage('protein');
    final avgCarbs = _getWeeklyAverage('carbs');
    final avgFats = _getWeeklyAverage('fats');
    final avgFiber = _getWeeklyAverage('fiber');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Week selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _previousWeek,
                    ),
                    Text(
                      '${DateFormat('MMM d').format(_weekStart)} - ${DateFormat('MMM d').format(weekEnd)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _nextWeek,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Weekly averages
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Averages',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceAround,
                          children: [
                            _buildAvgItem('Calories', avgCalories.round(), 'kcal'),
                            _buildAvgItem('Protein', avgProtein.round(), 'g'),
                            _buildAvgItem('Carbs', avgCarbs.round(), 'g'),
                            _buildAvgItem('Fats', avgFats.round(), 'g'),
                            _buildAvgItem('Fiber', avgFiber.round(), 'g'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Calorie trend chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Calorie Trend',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 200,
                          child: _buildCalorieChart(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Daily breakdown
                Text(
                  'Daily Breakdown',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ..._weeklyStats.map((stat) => _buildDayCard(stat)),
              ],
            ),
    );
  }

  Widget _buildAvgItem(String label, int value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value.toString(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          unit,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildCalorieChart() {
    if (_weeklyStats.isEmpty || _weeklyStats.every((s) => s.calories == 0)) {
      return Center(
        child: Text(
          'No data for this week',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    final maxCalories = _weeklyStats.map((s) => s.calories).reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.round().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value >= 0 && value < 7) {
                  return Text(
                    DateFormat('E').format(_weekStart.add(Duration(days: value.toInt()))),
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 6,
        minY: 0,
        maxY: maxCalories * 1.2,
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              7,
              (index) => FlSpot(index.toDouble(), _weeklyStats[index].calories),
            ),
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(DailyStats stat) {
    final isToday = stat.date.year == DateTime.now().year &&
        stat.date.month == DateTime.now().month &&
        stat.date.day == DateTime.now().day;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: isToday ? Colors.green.withOpacity(0.1) : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEE').format(stat.date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    DateFormat('MMM d').format(stat.date),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceAround,
                children: [
                  _buildStatValue('${stat.calories.round()}', 'kcal'),
                  _buildStatValue('${stat.protein.round()}g', 'P'),
                  _buildStatValue('${stat.carbs.round()}g', 'C'),
                  _buildStatValue('${stat.fats.round()}g', 'F'),
                  _buildStatValue('${stat.fiber.round()}g', 'Fb'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatValue(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }
}

class DailyStats {
  final DateTime date;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final double fiber;

  DailyStats({
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
  });
}

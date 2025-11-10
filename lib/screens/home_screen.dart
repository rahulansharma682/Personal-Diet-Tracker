import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/meal_log.dart';
import '../services/database_service.dart';
import 'add_meal_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  List<MealLog> _todaysMeals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() => _isLoading = true);
    final meals = await DatabaseService.instance.getMealLogsForDate(_selectedDate);
    setState(() {
      _todaysMeals = meals;
      _isLoading = false;
    });
  }

  NutritionSnapshot _calculateDailyTotal() {
    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFats = 0;
    double totalFiber = 0;

    for (var meal in _todaysMeals) {
      totalCalories += meal.nutrition.calories;
      totalProtein += meal.nutrition.protein;
      totalCarbs += meal.nutrition.carbs;
      totalFats += meal.nutrition.fats;
      totalFiber += meal.nutrition.fiber;
    }

    return NutritionSnapshot(
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fats: totalFats,
      fiber: totalFiber,
    );
  }

  void _navigateToAddMeal() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMealScreen(date: _selectedDate),
      ),
    );

    if (result == true) {
      _loadMeals();
    }
  }

  Future<void> _deleteMeal(MealLog meal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal'),
        content: Text('Delete ${meal.itemName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && meal.id != null) {
      await DatabaseService.instance.deleteMealLog(meal.id!);
      _loadMeals();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyTotal = _calculateDailyTotal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Tracker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Date selector
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () {
                          setState(() {
                            _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                          });
                          _loadMeals();
                        },
                      ),
                      Text(
                        DateFormat('EEEE, MMM d').format(_selectedDate),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          setState(() {
                            _selectedDate = _selectedDate.add(const Duration(days: 1));
                          });
                          _loadMeals();
                        },
                      ),
                    ],
                  ),
                ),

                // Daily summary card
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Total',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceAround,
                          children: [
                            _buildNutritionItem('Calories', '${dailyTotal.calories.round()}', 'kcal'),
                            _buildNutritionItem('Protein', '${dailyTotal.protein.round()}', 'g'),
                            _buildNutritionItem('Carbs', '${dailyTotal.carbs.round()}', 'g'),
                            _buildNutritionItem('Fats', '${dailyTotal.fats.round()}', 'g'),
                            _buildNutritionItem('Fiber', '${dailyTotal.fiber.round()}', 'g'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Meals list
                Expanded(
                  child: _todaysMeals.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.restaurant_menu,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No meals logged for this day',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _todaysMeals.length,
                          itemBuilder: (context, index) {
                            final meal = _todaysMeals[index];
                            return _buildMealCard(meal);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddMeal,
        icon: const Icon(Icons.add),
        label: const Text('Log Meal'),
      ),
    );
  }

  Widget _buildNutritionItem(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          unit,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildMealCard(MealLog meal) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getMealTypeColor(meal.mealType),
          child: Icon(_getMealTypeIcon(meal.mealType), color: Colors.white),
        ),
        title: Text(meal.itemName),
        subtitle: Text(
          '${meal.mealType.displayName} • ${meal.nutrition.calories.round()} kcal • '
          'P: ${meal.nutrition.protein.round()}g C: ${meal.nutrition.carbs.round()}g F: ${meal.nutrition.fats.round()}g Fb: ${meal.nutrition.fiber.round()}g',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _deleteMeal(meal),
        ),
      ),
    );
  }

  Color _getMealTypeColor(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Colors.orange;
      case MealType.lunch:
        return Colors.blue;
      case MealType.dinner:
        return Colors.purple;
      case MealType.snack:
        return Colors.green;
    }
  }

  IconData _getMealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.wb_sunny;
      case MealType.lunch:
        return Icons.lunch_dining;
      case MealType.dinner:
        return Icons.dinner_dining;
      case MealType.snack:
        return Icons.cookie;
    }
  }
}

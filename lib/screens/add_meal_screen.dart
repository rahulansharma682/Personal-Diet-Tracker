import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/meal_log.dart';
import '../models/serving_size.dart';
import '../services/database_service.dart';

class AddMealScreen extends StatefulWidget {
  final DateTime date;

  const AddMealScreen({super.key, required this.date});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  MealType _selectedMealType = MealType.breakfast;
  bool _showRecipes = true;
  List<Recipe> _recipes = [];
  List<Ingredient> _ingredients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final recipes = await DatabaseService.instance.getAllRecipes();
    final ingredients = await DatabaseService.instance.getAllIngredients();
    setState(() {
      _recipes = recipes;
      _ingredients = ingredients;
      _isLoading = false;
    });
  }

  Future<void> _logRecipe(Recipe recipe) async {
    final quantity = await _showQuantityDialog('How many servings?', recipe.servings.toDouble());
    if (quantity == null) return;

    final nutrition = await DatabaseService.instance.calculateRecipeNutrition(recipe);
    final factor = quantity / recipe.servings;

    final mealLog = MealLog(
      date: widget.date,
      mealType: _selectedMealType,
      recipeId: recipe.id,
      itemName: recipe.name,
      quantity: quantity,
      nutrition: NutritionSnapshot(
        calories: nutrition.calories * factor,
        protein: nutrition.protein * factor,
        carbs: nutrition.carbs * factor,
        fats: nutrition.fats * factor,
        fiber: nutrition.fiber * factor,
      ),
    );

    await DatabaseService.instance.createMealLog(mealLog);
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _logIngredient(Ingredient ingredient) async {
    // Load serving sizes for this ingredient
    final servingSizes = await DatabaseService.instance.getServingSizesForIngredient(ingredient.id!);

    if (servingSizes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No serving sizes available for this ingredient')),
        );
      }
      return;
    }

    // Show dialog to select serving size and quantity
    final result = await _showServingSizeDialog(ingredient, servingSizes);
    if (result == null) return;

    final servingSize = result['servingSize'] as ServingSize;
    final quantity = result['quantity'] as double;

    // Calculate total grams consumed
    final gramsConsumed = servingSize.grams * quantity;

    // Calculate nutrition based on per-100g values
    final factor = gramsConsumed / 100.0;

    final mealLog = MealLog(
      date: widget.date,
      mealType: _selectedMealType,
      ingredientId: ingredient.id,
      itemName: ingredient.name,
      servingSizeName: servingSize.name,
      quantity: quantity,
      gramsConsumed: gramsConsumed,
      nutrition: NutritionSnapshot(
        calories: ingredient.calories * factor,
        protein: ingredient.protein * factor,
        carbs: ingredient.carbs * factor,
        fats: ingredient.fats * factor,
        fiber: ingredient.fiber * factor,
      ),
    );

    await DatabaseService.instance.createMealLog(mealLog);
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<Map<String, dynamic>?> _showServingSizeDialog(
    Ingredient ingredient,
    List<ServingSize> servingSizes,
  ) async {
    ServingSize? selectedServing = servingSizes.first;
    final quantityController = TextEditingController(text: '1');

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Log ${ingredient.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<ServingSize>(
                value: selectedServing,
                decoration: const InputDecoration(
                  labelText: 'Serving Size',
                  border: OutlineInputBorder(),
                ),
                items: servingSizes.map((serving) {
                  return DropdownMenuItem(
                    value: serving,
                    child: Text(serving.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedServing = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Quantity (how many)',
                  helperText: selectedServing != null
                      ? 'e.g., 2 for "2 × ${selectedServing!.name}"'
                      : null,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final quantity = double.tryParse(quantityController.text);
                if (quantity != null && selectedServing != null) {
                  Navigator.pop(context, {
                    'servingSize': selectedServing,
                    'quantity': quantity,
                  });
                }
              },
              child: const Text('Log'),
            ),
          ],
        ),
      ),
    );
  }

  Future<double?> _showQuantityDialog(String title, double defaultValue) async {
    final controller = TextEditingController(text: defaultValue.toString());

    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Quantity',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              Navigator.pop(context, value);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Meal'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Meal type selector
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SegmentedButton<MealType>(
                    segments: const [
                      ButtonSegment(
                        value: MealType.breakfast,
                        label: Text('Breakfast'),
                        icon: Icon(Icons.wb_sunny),
                      ),
                      ButtonSegment(
                        value: MealType.lunch,
                        label: Text('Lunch'),
                        icon: Icon(Icons.lunch_dining),
                      ),
                      ButtonSegment(
                        value: MealType.dinner,
                        label: Text('Dinner'),
                        icon: Icon(Icons.dinner_dining),
                      ),
                      ButtonSegment(
                        value: MealType.snack,
                        label: Text('Snack'),
                        icon: Icon(Icons.cookie),
                      ),
                    ],
                    selected: {_selectedMealType},
                    onSelectionChanged: (Set<MealType> newSelection) {
                      setState(() {
                        _selectedMealType = newSelection.first;
                      });
                    },
                  ),
                ),

                // Recipe/Ingredient toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        label: Text('Recipes'),
                        icon: Icon(Icons.book),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text('Ingredients'),
                        icon: Icon(Icons.restaurant),
                      ),
                    ],
                    selected: {_showRecipes},
                    onSelectionChanged: (Set<bool> newSelection) {
                      setState(() {
                        _showRecipes = newSelection.first;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // List
                Expanded(
                  child: _showRecipes ? _buildRecipesList() : _buildIngredientsList(),
                ),
              ],
            ),
    );
  }

  Widget _buildRecipesList() {
    if (_recipes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No recipes yet',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create recipes in the Recipes tab',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _recipes.length,
      itemBuilder: (context, index) {
        final recipe = _recipes[index];
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.book),
          ),
          title: Text(recipe.name),
          subtitle: Text('${recipe.servings} servings • ${recipe.ingredients.length} ingredients'),
          trailing: const Icon(Icons.add_circle_outline),
          onTap: () => _logRecipe(recipe),
        );
      },
    );
  }

  Widget _buildIngredientsList() {
    if (_ingredients.isEmpty) {
      return const Center(child: Text('No ingredients available'));
    }

    return ListView.builder(
      itemCount: _ingredients.length,
      itemBuilder: (context, index) {
        final ingredient = _ingredients[index];
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.restaurant),
          ),
          title: Text(ingredient.name),
          subtitle: Text(
            '${ingredient.calories.round()} kcal per 100g',
          ),
          trailing: const Icon(Icons.add_circle_outline),
          onTap: () => _logIngredient(ingredient),
        );
      },
    );
  }
}

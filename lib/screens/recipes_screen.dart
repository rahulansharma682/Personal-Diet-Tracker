import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/serving_size.dart';
import '../services/database_service.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  List<Recipe> _recipes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    setState(() => _isLoading = true);
    final recipes = await DatabaseService.instance.getAllRecipes();
    setState(() {
      _recipes = recipes;
      _isLoading = false;
    });
  }

  void _addRecipe() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateRecipeScreen(),
      ),
    );

    if (result == true) {
      _loadRecipes();
    }
  }

  void _viewRecipe(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(recipe: recipe),
      ),
    );
  }

  Future<void> _deleteRecipe(Recipe recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recipe'),
        content: Text('Delete ${recipe.name}?'),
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

    if (confirm == true && recipe.id != null) {
      await DatabaseService.instance.deleteRecipe(recipe.id!);
      _loadRecipes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recipes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No recipes yet',
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = _recipes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.book),
                        ),
                        title: Text(recipe.name),
                        subtitle: Text(
                          '${recipe.servings} servings • ${recipe.ingredients.length} ingredients',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteRecipe(recipe),
                        ),
                        onTap: () => _viewRecipe(recipe),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Create Recipe'),
      ),
    );
  }
}

class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _servingsController = TextEditingController(text: '1');

  List<Ingredient> _availableIngredients = [];
  final List<RecipeIngredient> _selectedIngredients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  Future<void> _loadIngredients() async {
    final ingredients = await DatabaseService.instance.getAllIngredients();
    setState(() {
      _availableIngredients = ingredients;
      _isLoading = false;
    });
  }

  void _addIngredient() async {
    if (_availableIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No ingredients available. Add ingredients first.')),
      );
      return;
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _IngredientPickerDialog(
        ingredients: _availableIngredients,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedIngredients.add(RecipeIngredient(
          ingredientId: result['ingredient'].id!,
          servingSizeId: result['servingSizeId'],
          quantity: result['quantity'],
          ingredientName: result['ingredient'].name,
          servingSizeName: result['servingSizeName'],
        ));
      });
    }
  }

  void _removeIngredient(int index) {
    setState(() {
      _selectedIngredients.removeAt(index);
    });
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one ingredient')),
      );
      return;
    }

    final recipe = Recipe(
      name: _nameController.text,
      servings: int.parse(_servingsController.text),
      ingredients: _selectedIngredients,
    );

    await DatabaseService.instance.createRecipe(recipe);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Recipe'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Recipe Name',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value?.isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _servingsController,
                          decoration: const InputDecoration(
                            labelText: 'Number of Servings',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              value?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ingredients',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        TextButton.icon(
                          onPressed: _addIngredient,
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _selectedIngredients.isEmpty
                        ? Center(
                            child: Text(
                              'No ingredients added yet',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _selectedIngredients.length,
                            itemBuilder: (context, index) {
                              final ingredient = _selectedIngredients[index];
                              final displayText = ingredient.servingSizeName != null
                                  ? '${ingredient.quantity} × ${ingredient.servingSizeName}'
                                  : '${ingredient.quantity.round()}g';
                              return ListTile(
                                title: Text(ingredient.ingredientName),
                                subtitle: Text(displayText),
                                trailing: IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => _removeIngredient(index),
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveRecipe,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                        child: const Text('Save Recipe'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _IngredientPickerDialog extends StatefulWidget {
  final List<Ingredient> ingredients;

  const _IngredientPickerDialog({required this.ingredients});

  @override
  State<_IngredientPickerDialog> createState() => _IngredientPickerDialogState();
}

class _IngredientPickerDialogState extends State<_IngredientPickerDialog> {
  Ingredient? _selectedIngredient;
  ServingSize? _selectedServingSize;
  List<ServingSize> _availableServingSizes = [];
  final _quantityController = TextEditingController(text: '1');
  bool _isLoadingServings = false;

  Future<void> _loadServingSizes(int ingredientId) async {
    setState(() => _isLoadingServings = true);
    final servings = await DatabaseService.instance.getServingSizesForIngredient(ingredientId);
    setState(() {
      _availableServingSizes = servings;
      _selectedServingSize = servings.isNotEmpty ? servings.first : null;
      _isLoadingServings = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Ingredient'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<Ingredient>(
            value: _selectedIngredient,
            decoration: const InputDecoration(
              labelText: 'Select Ingredient',
              border: OutlineInputBorder(),
            ),
            items: widget.ingredients.map((ingredient) {
              return DropdownMenuItem(
                value: ingredient,
                child: Text(ingredient.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedIngredient = value;
                _selectedServingSize = null;
                _availableServingSizes = [];
              });
              if (value?.id != null) {
                _loadServingSizes(value!.id!);
              }
            },
          ),
          const SizedBox(height: 16),
          if (_isLoadingServings)
            const CircularProgressIndicator()
          else if (_availableServingSizes.isNotEmpty)
            DropdownButtonFormField<ServingSize>(
              value: _selectedServingSize,
              decoration: const InputDecoration(
                labelText: 'Serving Size',
                border: OutlineInputBorder(),
              ),
              items: _availableServingSizes.map((serving) {
                return DropdownMenuItem(
                  value: serving,
                  child: Text(serving.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedServingSize = value;
                });
              },
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _quantityController,
            decoration: InputDecoration(
              labelText: _selectedServingSize != null
                  ? 'Quantity (how many)'
                  : 'Quantity',
              border: const OutlineInputBorder(),
              helperText: _selectedServingSize != null
                  ? 'e.g., 2 for "2 × ${_selectedServingSize!.name}"'
                  : null,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            if (_selectedIngredient != null &&
                _selectedServingSize != null &&
                _quantityController.text.isNotEmpty) {
              Navigator.pop(context, {
                'ingredient': _selectedIngredient,
                'servingSizeId': _selectedServingSize!.id,
                'servingSizeName': _selectedServingSize!.name,
                'quantity': double.parse(_quantityController.text),
              });
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Map<String, dynamic>> _nutritionFuture;

  @override
  void initState() {
    super.initState();
    _nutritionFuture = _calculateNutrition();
  }

  Future<Map<String, dynamic>> _calculateNutrition() async {
    final nutrition = await DatabaseService.instance.calculateRecipeNutrition(widget.recipe);
    return {
      'total': nutrition,
      'perServing': {
        'calories': nutrition.calories / widget.recipe.servings,
        'protein': nutrition.protein / widget.recipe.servings,
        'carbs': nutrition.carbs / widget.recipe.servings,
        'fats': nutrition.fats / widget.recipe.servings,
        'fiber': nutrition.fiber / widget.recipe.servings,
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _nutritionFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final perServing = snapshot.data!['perServing'];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nutrition per Serving',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        alignment: WrapAlignment.spaceAround,
                        children: [
                          _buildNutritionItem(
                            'Calories',
                            '${perServing['calories'].round()}',
                            'kcal',
                          ),
                          _buildNutritionItem(
                            'Protein',
                            '${perServing['protein'].round()}',
                            'g',
                          ),
                          _buildNutritionItem(
                            'Carbs',
                            '${perServing['carbs'].round()}',
                            'g',
                          ),
                          _buildNutritionItem(
                            'Fats',
                            '${perServing['fats'].round()}',
                            'g',
                          ),
                          _buildNutritionItem(
                            'Fiber',
                            '${perServing['fiber'].round()}',
                            'g',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ingredients (${widget.recipe.servings} servings)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...widget.recipe.ingredients.map((ingredient) {
                final displayText = ingredient.servingSizeName != null
                    ? '${ingredient.quantity} × ${ingredient.servingSizeName}'
                    : '${ingredient.quantity.round()}g';
                return ListTile(
                  leading: const Icon(Icons.fiber_manual_record, size: 8),
                  title: Text(ingredient.ingredientName),
                  trailing: Text(displayText),
                );
              }),
            ],
          );
        },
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
}

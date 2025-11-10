import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../models/serving_size.dart';
import '../services/database_service.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  List<Ingredient> _ingredients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  Future<void> _loadIngredients() async {
    setState(() => _isLoading = true);
    final ingredients = await DatabaseService.instance.getAllIngredients();
    setState(() {
      _ingredients = ingredients;
      _isLoading = false;
    });
  }

  void _addIngredient() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditIngredientScreen(),
      ),
    );

    if (result == true) {
      _loadIngredients();
    }
  }

  void _editIngredient(Ingredient ingredient) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditIngredientScreen(ingredient: ingredient),
      ),
    );

    if (result == true) {
      _loadIngredients();
    }
  }

  Future<void> _deleteIngredient(Ingredient ingredient) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Ingredient'),
        content: Text('Delete ${ingredient.name}?'),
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

    if (confirm == true && ingredient.id != null) {
      await DatabaseService.instance.deleteIngredient(ingredient.id!);
      _loadIngredients();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredients'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ingredients.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No ingredients yet',
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _ingredients.length,
                  itemBuilder: (context, index) {
                    final ingredient = _ingredients[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.restaurant),
                        ),
                        title: Text(ingredient.name),
                        subtitle: Text(
                          'Per 100g: '
                          '${ingredient.calories.round()} kcal, '
                          'P: ${ingredient.protein.round()}g, '
                          'C: ${ingredient.carbs.round()}g, '
                          'F: ${ingredient.fats.round()}g',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _editIngredient(ingredient),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteIngredient(ingredient),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addIngredient,
        icon: const Icon(Icons.add),
        label: const Text('Add Ingredient'),
      ),
    );
  }
}

class AddEditIngredientScreen extends StatefulWidget {
  final Ingredient? ingredient;

  const AddEditIngredientScreen({super.key, this.ingredient});

  @override
  State<AddEditIngredientScreen> createState() => _AddEditIngredientScreenState();
}

class _AddEditIngredientScreenState extends State<AddEditIngredientScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatsController;
  late TextEditingController _fiberController;

  List<ServingSize> _servingSizes = [];
  bool _isLoadingServings = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.ingredient?.name ?? '');
    _caloriesController = TextEditingController(
      text: widget.ingredient?.calories.toString() ?? '',
    );
    _proteinController = TextEditingController(
      text: widget.ingredient?.protein.toString() ?? '',
    );
    _carbsController = TextEditingController(
      text: widget.ingredient?.carbs.toString() ?? '',
    );
    _fatsController = TextEditingController(
      text: widget.ingredient?.fats.toString() ?? '',
    );
    _fiberController = TextEditingController(
      text: widget.ingredient?.fiber.toString() ?? '',
    );

    // Load existing serving sizes if editing
    if (widget.ingredient?.id != null) {
      _loadServingSizes();
    } else {
      // Default serving sizes for new ingredients
      _servingSizes = [
        ServingSize(
          ingredientId: 0, // Will be set when ingredient is created
          name: '100g',
          grams: 100,
          isDefault: true,
        ),
      ];
    }
  }

  Future<void> _loadServingSizes() async {
    if (widget.ingredient?.id == null) return;

    setState(() => _isLoadingServings = true);
    final servings = await DatabaseService.instance.getServingSizesForIngredient(widget.ingredient!.id!);
    setState(() {
      _servingSizes = servings;
      _isLoadingServings = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _fiberController.dispose();
    super.dispose();
  }

  void _addServingSize() {
    showDialog(
      context: context,
      builder: (context) => _ServingSizeDialog(
        onSave: (name, grams, isDefault) {
          setState(() {
            // If this is set as default, unset others
            if (isDefault) {
              for (var serving in _servingSizes) {
                serving = serving.copyWith(isDefault: false);
              }
              _servingSizes = _servingSizes.map((s) => s.copyWith(isDefault: false)).toList();
            }

            _servingSizes.add(ServingSize(
              ingredientId: widget.ingredient?.id ?? 0,
              name: name,
              grams: grams,
              isDefault: isDefault,
            ));
          });
        },
      ),
    );
  }

  void _editServingSize(int index) {
    final serving = _servingSizes[index];
    showDialog(
      context: context,
      builder: (context) => _ServingSizeDialog(
        servingSize: serving,
        onSave: (name, grams, isDefault) {
          setState(() {
            // If this is set as default, unset others
            if (isDefault) {
              _servingSizes = _servingSizes.map((s) => s.copyWith(isDefault: false)).toList();
            }

            _servingSizes[index] = serving.copyWith(
              name: name,
              grams: grams,
              isDefault: isDefault,
            );
          });
        },
      ),
    );
  }

  void _deleteServingSize(int index) {
    setState(() {
      _servingSizes.removeAt(index);
    });
  }

  Future<void> _saveIngredient() async {
    if (!_formKey.currentState!.validate()) return;

    if (_servingSizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one serving size')),
      );
      return;
    }

    final ingredient = Ingredient(
      id: widget.ingredient?.id,
      name: _nameController.text,
      calories: double.parse(_caloriesController.text),
      protein: double.parse(_proteinController.text),
      carbs: double.parse(_carbsController.text),
      fats: double.parse(_fatsController.text),
      fiber: double.parse(_fiberController.text),
    );

    int ingredientId;
    if (widget.ingredient == null) {
      ingredientId = await DatabaseService.instance.createIngredient(ingredient);
    } else {
      await DatabaseService.instance.updateIngredient(ingredient);
      ingredientId = widget.ingredient!.id!;

      // Delete existing serving sizes
      final existingServings = await DatabaseService.instance.getServingSizesForIngredient(ingredientId);
      for (var serving in existingServings) {
        if (serving.id != null) {
          await DatabaseService.instance.deleteServingSize(serving.id!);
        }
      }
    }

    // Save all serving sizes
    for (var serving in _servingSizes) {
      await DatabaseService.instance.createServingSize(
        serving.copyWith(ingredientId: ingredientId),
      );
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ingredient == null ? 'Add Ingredient' : 'Edit Ingredient'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Ingredient Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            Text(
              'Nutrition (per 100g)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _caloriesController,
              decoration: const InputDecoration(
                labelText: 'Calories',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _proteinController,
                    decoration: const InputDecoration(
                      labelText: 'Protein (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _carbsController,
                    decoration: const InputDecoration(
                      labelText: 'Carbs (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _fatsController,
                    decoration: const InputDecoration(
                      labelText: 'Fats (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _fiberController,
                    decoration: const InputDecoration(
                      labelText: 'Fiber (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Serving Sizes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _addServingSize,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_servingSizes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No serving sizes added yet',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ..._servingSizes.asMap().entries.map((entry) {
                final index = entry.key;
                final serving = entry.value;
                return Card(
                  child: ListTile(
                    leading: serving.isDefault
                        ? const Icon(Icons.star, color: Colors.amber)
                        : const Icon(Icons.star_border),
                    title: Text(serving.name),
                    subtitle: Text('${serving.grams}g'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _editServingSize(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          onPressed: () => _deleteServingSize(index),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveIngredient,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: Text(widget.ingredient == null ? 'Add Ingredient' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServingSizeDialog extends StatefulWidget {
  final ServingSize? servingSize;
  final Function(String name, double grams, bool isDefault) onSave;

  const _ServingSizeDialog({
    this.servingSize,
    required this.onSave,
  });

  @override
  State<_ServingSizeDialog> createState() => _ServingSizeDialogState();
}

class _ServingSizeDialogState extends State<_ServingSizeDialog> {
  late TextEditingController _nameController;
  late TextEditingController _gramsController;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.servingSize?.name ?? '');
    _gramsController = TextEditingController(
      text: widget.servingSize?.grams.toString() ?? '',
    );
    _isDefault = widget.servingSize?.isDefault ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gramsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.servingSize == null ? 'Add Serving Size' : 'Edit Serving Size'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name (e.g., "1 medium banana", "1 cup")',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _gramsController,
            decoration: const InputDecoration(
              labelText: 'Grams',
              border: OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('Set as default'),
            value: _isDefault,
            onChanged: (value) {
              setState(() => _isDefault = value ?? false);
            },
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
            if (_nameController.text.isEmpty || _gramsController.text.isEmpty) {
              return;
            }
            widget.onSave(
              _nameController.text,
              double.parse(_gramsController.text),
              _isDefault,
            );
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

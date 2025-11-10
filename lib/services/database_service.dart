import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/meal_log.dart';
import '../models/serving_size.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('diet_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Ingredients table (nutrition values are per 100g)
    await db.execute('''
      CREATE TABLE ingredients(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        carbs REAL NOT NULL,
        fats REAL NOT NULL,
        fiber REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Serving sizes table
    await db.execute('''
      CREATE TABLE serving_sizes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ingredient_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        grams REAL NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE CASCADE
      )
    ''');

    // Recipes table
    await db.execute('''
      CREATE TABLE recipes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        servings INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Recipe ingredients junction table
    await db.execute('''
      CREATE TABLE recipe_ingredients(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id INTEGER NOT NULL,
        ingredient_id INTEGER NOT NULL,
        serving_size_id INTEGER,
        quantity REAL NOT NULL,
        FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
        FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE CASCADE,
        FOREIGN KEY (serving_size_id) REFERENCES serving_sizes(id)
      )
    ''');

    // Meal logs table
    await db.execute('''
      CREATE TABLE meal_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        recipe_id INTEGER,
        ingredient_id INTEGER,
        item_name TEXT NOT NULL,
        serving_size_name TEXT,
        quantity REAL NOT NULL,
        grams_consumed REAL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        carbs REAL NOT NULL,
        fats REAL NOT NULL,
        fiber REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (recipe_id) REFERENCES recipes(id),
        FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_meal_logs_date ON meal_logs(date)');
    await db.execute('CREATE INDEX idx_recipe_ingredients_recipe ON recipe_ingredients(recipe_id)');
    await db.execute('CREATE INDEX idx_serving_sizes_ingredient ON serving_sizes(ingredient_id)');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Migration from version 1 to 2: Add serving sizes support

      // Create serving_sizes table
      await db.execute('''
        CREATE TABLE serving_sizes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          ingredient_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          grams REAL NOT NULL,
          is_default INTEGER NOT NULL DEFAULT 0,
          FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE CASCADE
        )
      ''');

      await db.execute('CREATE INDEX idx_serving_sizes_ingredient ON serving_sizes(ingredient_id)');

      // Migrate existing ingredients: convert serving_size to a default serving size
      // First, get all existing ingredients
      final ingredients = await db.query('ingredients');

      for (var ingredient in ingredients) {
        final ingredientId = ingredient['id'] as int;
        final servingSize = ingredient['serving_size'] as double;
        final calories = ingredient['calories'] as double;
        final protein = ingredient['protein'] as double;
        final carbs = ingredient['carbs'] as double;
        final fats = ingredient['fats'] as double;
        final fiber = ingredient['fiber'] as double;

        // Convert nutrition from "per serving" to "per 100g"
        final factor = 100.0 / servingSize;

        await db.update(
          'ingredients',
          {
            'calories': calories * factor,
            'protein': protein * factor,
            'carbs': carbs * factor,
            'fats': fats * factor,
            'fiber': fiber * factor,
          },
          where: 'id = ?',
          whereArgs: [ingredientId],
        );

        // Create default serving sizes
        // Add "100g" as base
        await db.insert('serving_sizes', {
          'ingredient_id': ingredientId,
          'name': '100g',
          'grams': 100.0,
          'is_default': 1,
        });

        // Add original serving size if different from 100g
        if ((servingSize - 100.0).abs() > 0.1) {
          await db.insert('serving_sizes', {
            'ingredient_id': ingredientId,
            'name': '${servingSize.round()}g',
            'grams': servingSize,
            'is_default': 0,
          });
        }
      }

      // Remove serving_size column from ingredients table
      // SQLite doesn't support DROP COLUMN, so we need to recreate the table
      await db.execute('''
        CREATE TABLE ingredients_new(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          calories REAL NOT NULL,
          protein REAL NOT NULL,
          carbs REAL NOT NULL,
          fats REAL NOT NULL,
          fiber REAL NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        INSERT INTO ingredients_new (id, name, calories, protein, carbs, fats, fiber, created_at)
        SELECT id, name, calories, protein, carbs, fats, fiber, created_at FROM ingredients
      ''');

      await db.execute('DROP TABLE ingredients');
      await db.execute('ALTER TABLE ingredients_new RENAME TO ingredients');

      // Add serving_size_id to recipe_ingredients
      await db.execute('''
        CREATE TABLE recipe_ingredients_new(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          recipe_id INTEGER NOT NULL,
          ingredient_id INTEGER NOT NULL,
          serving_size_id INTEGER,
          quantity REAL NOT NULL,
          FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
          FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE CASCADE,
          FOREIGN KEY (serving_size_id) REFERENCES serving_sizes(id)
        )
      ''');

      await db.execute('''
        INSERT INTO recipe_ingredients_new (id, recipe_id, ingredient_id, serving_size_id, quantity)
        SELECT id, recipe_id, ingredient_id, NULL, quantity FROM recipe_ingredients
      ''');

      await db.execute('DROP TABLE recipe_ingredients');
      await db.execute('ALTER TABLE recipe_ingredients_new RENAME TO recipe_ingredients');
      await db.execute('CREATE INDEX idx_recipe_ingredients_recipe ON recipe_ingredients(recipe_id)');

      // Add serving_size_name and grams_consumed to meal_logs
      await db.execute('''
        CREATE TABLE meal_logs_new(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL,
          meal_type TEXT NOT NULL,
          recipe_id INTEGER,
          ingredient_id INTEGER,
          item_name TEXT NOT NULL,
          serving_size_name TEXT,
          quantity REAL NOT NULL,
          grams_consumed REAL,
          calories REAL NOT NULL,
          protein REAL NOT NULL,
          carbs REAL NOT NULL,
          fats REAL NOT NULL,
          fiber REAL NOT NULL,
          created_at TEXT NOT NULL,
          FOREIGN KEY (recipe_id) REFERENCES recipes(id),
          FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
        )
      ''');

      await db.execute('''
        INSERT INTO meal_logs_new
        (id, date, meal_type, recipe_id, ingredient_id, item_name, serving_size_name,
         quantity, grams_consumed, calories, protein, carbs, fats, fiber, created_at)
        SELECT id, date, meal_type, recipe_id, ingredient_id, item_name, NULL,
               quantity, NULL, calories, protein, carbs, fats, fiber, created_at
        FROM meal_logs
      ''');

      await db.execute('DROP TABLE meal_logs');
      await db.execute('ALTER TABLE meal_logs_new RENAME TO meal_logs');
      await db.execute('CREATE INDEX idx_meal_logs_date ON meal_logs(date)');
    }
  }

  // INGREDIENT OPERATIONS
  Future<int> createIngredient(Ingredient ingredient) async {
    final db = await database;
    return await db.insert('ingredients', ingredient.toMap());
  }

  Future<List<Ingredient>> getAllIngredients() async {
    final db = await database;
    final result = await db.query('ingredients', orderBy: 'name ASC');
    return result.map((map) => Ingredient.fromMap(map)).toList();
  }

  Future<Ingredient?> getIngredient(int id) async {
    final db = await database;
    final result = await db.query(
      'ingredients',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Ingredient.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateIngredient(Ingredient ingredient) async {
    final db = await database;
    return await db.update(
      'ingredients',
      ingredient.toMap(),
      where: 'id = ?',
      whereArgs: [ingredient.id],
    );
  }

  Future<int> deleteIngredient(int id) async {
    final db = await database;
    return await db.delete(
      'ingredients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // RECIPE OPERATIONS
  Future<int> createRecipe(Recipe recipe) async {
    final db = await database;

    return await db.transaction((txn) async {
      // Insert recipe
      final recipeId = await txn.insert('recipes', recipe.toMap());

      // Insert recipe ingredients
      for (var ingredient in recipe.ingredients) {
        await txn.insert('recipe_ingredients', {
          'recipe_id': recipeId,
          'ingredient_id': ingredient.ingredientId,
          'serving_size_id': ingredient.servingSizeId,
          'quantity': ingredient.quantity,
        });
      }

      return recipeId;
    });
  }

  Future<List<Recipe>> getAllRecipes() async {
    final db = await database;
    final recipeResults = await db.query('recipes', orderBy: 'name ASC');

    List<Recipe> recipes = [];
    for (var recipeMap in recipeResults) {
      final recipeId = recipeMap['id'] as int;

      // Get ingredients for this recipe with serving sizes
      final ingredientResults = await db.rawQuery('''
        SELECT ri.ingredient_id, ri.serving_size_id, ri.quantity,
               i.name as ingredient_name, ss.name as serving_size_name
        FROM recipe_ingredients ri
        JOIN ingredients i ON ri.ingredient_id = i.id
        LEFT JOIN serving_sizes ss ON ri.serving_size_id = ss.id
        WHERE ri.recipe_id = ?
      ''', [recipeId]);

      final ingredients = ingredientResults.map((map) => RecipeIngredient.fromMap(map)).toList();
      recipes.add(Recipe.fromMap(recipeMap, ingredients));
    }

    return recipes;
  }

  Future<Recipe?> getRecipe(int id) async {
    final db = await database;
    final recipeResult = await db.query(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (recipeResult.isEmpty) return null;

    final ingredientResults = await db.rawQuery('''
      SELECT ri.ingredient_id, ri.serving_size_id, ri.quantity,
             i.name as ingredient_name, ss.name as serving_size_name
      FROM recipe_ingredients ri
      JOIN ingredients i ON ri.ingredient_id = i.id
      LEFT JOIN serving_sizes ss ON ri.serving_size_id = ss.id
      WHERE ri.recipe_id = ?
    ''', [id]);

    final ingredients = ingredientResults.map((map) => RecipeIngredient.fromMap(map)).toList();
    return Recipe.fromMap(recipeResult.first, ingredients);
  }

  Future<int> deleteRecipe(int id) async {
    final db = await database;
    return await db.transaction((txn) async {
      await txn.delete('recipe_ingredients', where: 'recipe_id = ?', whereArgs: [id]);
      return await txn.delete('recipes', where: 'id = ?', whereArgs: [id]);
    });
  }

  // MEAL LOG OPERATIONS
  Future<int> createMealLog(MealLog mealLog) async {
    final db = await database;
    return await db.insert('meal_logs', mealLog.toMap());
  }

  Future<List<MealLog>> getMealLogsForDate(DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    final result = await db.query(
      'meal_logs',
      where: 'date = ?',
      whereArgs: [dateStr],
      orderBy: 'created_at ASC',
    );
    return result.map((map) => MealLog.fromMap(map)).toList();
  }

  Future<List<MealLog>> getMealLogsForDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];
    final result = await db.query(
      'meal_logs',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startStr, endStr],
      orderBy: 'date ASC, created_at ASC',
    );
    return result.map((map) => MealLog.fromMap(map)).toList();
  }

  Future<int> deleteMealLog(int id) async {
    final db = await database;
    return await db.delete(
      'meal_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SERVING SIZE OPERATIONS
  Future<int> createServingSize(ServingSize servingSize) async {
    final db = await database;

    // If this is being set as default, unset other defaults for this ingredient
    if (servingSize.isDefault) {
      await db.update(
        'serving_sizes',
        {'is_default': 0},
        where: 'ingredient_id = ?',
        whereArgs: [servingSize.ingredientId],
      );
    }

    return await db.insert('serving_sizes', servingSize.toMap());
  }

  Future<List<ServingSize>> getServingSizesForIngredient(int ingredientId) async {
    final db = await database;
    final result = await db.query(
      'serving_sizes',
      where: 'ingredient_id = ?',
      whereArgs: [ingredientId],
      orderBy: 'is_default DESC, grams ASC',
    );
    return result.map((map) => ServingSize.fromMap(map)).toList();
  }

  Future<ServingSize?> getServingSize(int id) async {
    final db = await database;
    final result = await db.query(
      'serving_sizes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return ServingSize.fromMap(result.first);
    }
    return null;
  }

  Future<ServingSize?> getDefaultServingSize(int ingredientId) async {
    final db = await database;
    final result = await db.query(
      'serving_sizes',
      where: 'ingredient_id = ? AND is_default = 1',
      whereArgs: [ingredientId],
      limit: 1,
    );
    if (result.isNotEmpty) {
      return ServingSize.fromMap(result.first);
    }
    // If no default, return first available
    final allServings = await getServingSizesForIngredient(ingredientId);
    return allServings.isNotEmpty ? allServings.first : null;
  }

  Future<int> updateServingSize(ServingSize servingSize) async {
    final db = await database;

    // If this is being set as default, unset other defaults for this ingredient
    if (servingSize.isDefault) {
      await db.update(
        'serving_sizes',
        {'is_default': 0},
        where: 'ingredient_id = ? AND id != ?',
        whereArgs: [servingSize.ingredientId, servingSize.id],
      );
    }

    return await db.update(
      'serving_sizes',
      servingSize.toMap(),
      where: 'id = ?',
      whereArgs: [servingSize.id],
    );
  }

  Future<int> deleteServingSize(int id) async {
    final db = await database;
    return await db.delete(
      'serving_sizes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // HELPER METHODS
  Future<NutritionSnapshot> calculateRecipeNutrition(Recipe recipe) async {
    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFats = 0;
    double totalFiber = 0;

    for (var recipeIngredient in recipe.ingredients) {
      final ingredient = await getIngredient(recipeIngredient.ingredientId);
      if (ingredient != null) {
        // Get total grams consumed
        double gramsConsumed = 0;

        if (recipeIngredient.servingSizeId != null) {
          // Using a serving size
          final servingSize = await getServingSize(recipeIngredient.servingSizeId!);
          if (servingSize != null) {
            gramsConsumed = servingSize.grams * recipeIngredient.quantity;
          }
        } else {
          // Direct gram amount (fallback for old data)
          gramsConsumed = recipeIngredient.quantity;
        }

        // Calculate nutrition based on per-100g values
        final factor = gramsConsumed / 100.0;
        totalCalories += ingredient.calories * factor;
        totalProtein += ingredient.protein * factor;
        totalCarbs += ingredient.carbs * factor;
        totalFats += ingredient.fats * factor;
        totalFiber += ingredient.fiber * factor;
      }
    }

    return NutritionSnapshot(
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fats: totalFats,
      fiber: totalFiber,
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

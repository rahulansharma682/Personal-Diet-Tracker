import '../models/ingredient.dart';
import '../models/serving_size.dart';
import 'database_service.dart';

class SeedData {
  static Future<void> seedIngredients() async {
    final db = DatabaseService.instance;

    // Check if we already have data
    final existing = await db.getAllIngredients();
    if (existing.isNotEmpty) {
      return; // Already seeded
    }

    // All nutrition values are per 100g (RAW/UNCOOKED)
    final ingredientsData = [
      // ===== FRUITS (RAW) =====
      {
        'ingredient': Ingredient(
          name: 'Apple (raw)',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fats: 0.2,
          fiber: 2.4,
        ),
        'servings': [
          {'name': '1 medium (182g)', 'grams': 182.0, 'default': true},
          {'name': '1 small (149g)', 'grams': 149.0, 'default': false},
          {'name': '1 large (223g)', 'grams': 223.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Blueberries (raw)',
          calories: 57,
          protein: 0.7,
          carbs: 14,
          fats: 0.3,
          fiber: 2.4,
        ),
        'servings': [
          {'name': '1 cup (148g)', 'grams': 148.0, 'default': true},
          {'name': '1/2 cup (74g)', 'grams': 74.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Strawberries (raw)',
          calories: 32,
          protein: 0.7,
          carbs: 8,
          fats: 0.3,
          fiber: 2,
        ),
        'servings': [
          {'name': '1 cup whole (144g)', 'grams': 144.0, 'default': true},
          {'name': '1 cup sliced (166g)', 'grams': 166.0, 'default': false},
          {'name': '1 large berry (18g)', 'grams': 18.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Banana (raw)',
          calories: 89,
          protein: 1.1,
          carbs: 23,
          fats: 0.3,
          fiber: 2.6,
        ),
        'servings': [
          {'name': '1 medium (118g)', 'grams': 118.0, 'default': true},
          {'name': '1 small (101g)', 'grams': 101.0, 'default': false},
          {'name': '1 large (136g)', 'grams': 136.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Kiwi (raw)',
          calories: 61,
          protein: 1.1,
          carbs: 15,
          fats: 0.5,
          fiber: 3,
        ),
        'servings': [
          {'name': '1 medium (69g)', 'grams': 69.0, 'default': true},
          {'name': '1 large (91g)', 'grams': 91.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== VEGETABLES (RAW) =====
      {
        'ingredient': Ingredient(
          name: 'Tomato (raw)',
          calories: 18,
          protein: 0.9,
          carbs: 4,
          fats: 0.2,
          fiber: 1.2,
        ),
        'servings': [
          {'name': '1 medium (123g)', 'grams': 123.0, 'default': true},
          {'name': '1 large (182g)', 'grams': 182.0, 'default': false},
          {'name': '1 cup chopped (180g)', 'grams': 180.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Red Onion (raw)',
          calories: 40,
          protein: 1.1,
          carbs: 9,
          fats: 0.1,
          fiber: 1.7,
        ),
        'servings': [
          {'name': '1 medium (110g)', 'grams': 110.0, 'default': true},
          {'name': '1 cup chopped (160g)', 'grams': 160.0, 'default': false},
          {'name': '1/2 cup chopped (80g)', 'grams': 80.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Carrot (raw)',
          calories: 41,
          protein: 0.9,
          carbs: 10,
          fats: 0.2,
          fiber: 2.8,
        ),
        'servings': [
          {'name': '1 medium (61g)', 'grams': 61.0, 'default': true},
          {'name': '1 large (72g)', 'grams': 72.0, 'default': false},
          {'name': '1 cup chopped (128g)', 'grams': 128.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Spinach (raw)',
          calories: 23,
          protein: 2.9,
          carbs: 4,
          fats: 0.4,
          fiber: 2.2,
        ),
        'servings': [
          {'name': '1 cup (30g)', 'grams': 30.0, 'default': true},
          {'name': '2 cups (60g)', 'grams': 60.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Potato (raw)',
          calories: 77,
          protein: 2,
          carbs: 17,
          fats: 0.1,
          fiber: 2.1,
        ),
        'servings': [
          {'name': '1 medium (173g)', 'grams': 173.0, 'default': true},
          {'name': '1 large (369g)', 'grams': 369.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Green Bell Pepper (raw)',
          calories: 20,
          protein: 0.9,
          carbs: 5,
          fats: 0.2,
          fiber: 1.7,
        ),
        'servings': [
          {'name': '1 medium (119g)', 'grams': 119.0, 'default': true},
          {'name': '1 cup chopped (149g)', 'grams': 149.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Avocado (raw)',
          calories: 160,
          protein: 2,
          carbs: 9,
          fats: 15,
          fiber: 7,
        ),
        'servings': [
          {'name': '1 medium (150g)', 'grams': 150.0, 'default': true},
          {'name': '1/2 medium (75g)', 'grams': 75.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== DAIRY =====
      {
        'ingredient': Ingredient(
          name: '2% Milk',
          calories: 50,
          protein: 3.3,
          carbs: 5,
          fats: 2,
          fiber: 0,
        ),
        'servings': [
          {'name': '1 cup (240ml)', 'grams': 240.0, 'default': true},
          {'name': '1/2 cup (120ml)', 'grams': 120.0, 'default': false},
          {'name': '100ml', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Whole Milk',
          calories: 61,
          protein: 3.2,
          carbs: 5,
          fats: 3.3,
          fiber: 0,
        ),
        'servings': [
          {'name': '1 cup (240ml)', 'grams': 240.0, 'default': true},
          {'name': '1/2 cup (120ml)', 'grams': 120.0, 'default': false},
          {'name': '100ml', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Whole Milk Greek Yogurt',
          calories: 97,
          protein: 9,
          carbs: 4,
          fats: 5,
          fiber: 0,
        ),
        'servings': [
          {'name': '1 cup (227g)', 'grams': 227.0, 'default': true},
          {'name': '1/2 cup (113g)', 'grams': 113.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Non-Fat Greek Yogurt',
          calories: 59,
          protein: 10,
          carbs: 4,
          fats: 0.4,
          fiber: 0,
        ),
        'servings': [
          {'name': '1 cup (227g)', 'grams': 227.0, 'default': true},
          {'name': '1/2 cup (113g)', 'grams': 113.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== EGGS (RAW) =====
      {
        'ingredient': Ingredient(
          name: 'Large Egg (raw)',
          calories: 143,
          protein: 13,
          carbs: 1,
          fats: 10,
          fiber: 0,
        ),
        'servings': [
          {'name': '1 large egg (50g)', 'grams': 50.0, 'default': true},
          {'name': '2 large eggs (100g)', 'grams': 100.0, 'default': false},
          {'name': '1 medium egg (44g)', 'grams': 44.0, 'default': false},
          {'name': '1 jumbo egg (63g)', 'grams': 63.0, 'default': false},
        ]
      },

      // ===== PASTA & GRAINS (DRY) =====
      {
        'ingredient': Ingredient(
          name: 'Plant Pasta (uncooked)',
          calories: 339,
          protein: 18,
          carbs: 68,
          fats: 18,
          fiber: 9,
        ),
        'servings': [
          {'name': '56g serving', 'grams': 56.0, 'default': true},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== OATS & NUTS (RAW/DRY) =====
      {
        'ingredient': Ingredient(
          name: 'Oats (rolled, dry)',
          calories: 389,
          protein: 17,
          carbs: 66,
          fats: 7,
          fiber: 11,
        ),
        'servings': [
          {'name': '1/2 cup (40g)', 'grams': 40.0, 'default': true},
          {'name': '1 cup (80g)', 'grams': 80.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Almonds (raw)',
          calories: 579,
          protein: 21,
          carbs: 22,
          fats: 50,
          fiber: 13,
        ),
        'servings': [
          {'name': '1 oz (28g)', 'grams': 28.0, 'default': true},
          {'name': '1/4 cup (36g)', 'grams': 36.0, 'default': false},
          {'name': '10 almonds (14g)', 'grams': 14.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Walnuts (raw)',
          calories: 654,
          protein: 15,
          carbs: 14,
          fats: 65,
          fiber: 7,
        ),
        'servings': [
          {'name': '1 oz (28g)', 'grams': 28.0, 'default': true},
          {'name': '1/4 cup (30g)', 'grams': 30.0, 'default': false},
          {'name': '7 halves (14g)', 'grams': 14.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Chia Seeds',
          calories: 486,
          protein: 17,
          carbs: 42,
          fats: 31,
          fiber: 34,
        ),
        'servings': [
          {'name': '1 tbsp (12g)', 'grams': 12.0, 'default': true},
          {'name': '2 tbsp (24g)', 'grams': 24.0, 'default': false},
          {'name': '1 oz (28g)', 'grams': 28.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== PROTEIN SUPPLEMENTS =====
      {
        'ingredient': Ingredient(
          name: 'Whey Protein',
          calories: 400,
          protein: 83,
          carbs: 13,
          fats: 3,
          fiber: 0,
        ),
        'servings': [
          {'name': '1 scoop (30g)', 'grams': 30.0, 'default': true},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== INDIAN PANEER =====
      {
        'ingredient': Ingredient(
          name: 'Low Fat Paneer',
          calories: 160,
          protein: 18,
          carbs: 3,
          fats: 8,
          fiber: 0,
        ),
        'servings': [
          {'name': '100g', 'grams': 100.0, 'default': true},
          {'name': '50g', 'grams': 50.0, 'default': false},
          {'name': '150g', 'grams': 150.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Malai Paneer (Full Fat)',
          calories: 310,
          protein: 18,
          carbs: 4,
          fats: 25,
          fiber: 0,
        ),
        'servings': [
          {'name': '118g', 'grams': 118.0, 'default': true},
          {'name': '100g', 'grams': 100.0, 'default': false},
          {'name': '50g', 'grams': 50.0, 'default': false},
        ]
      },

      // ===== INDIAN BREADS =====
      {
        'ingredient': Ingredient(
          name: 'Chapati (uncooked dough)',
          calories: 297,
          protein: 12,
          carbs: 51,
          fats: 7,
          fiber: 7,
        ),
        'servings': [
          {'name': '1 chapati (40g)', 'grams': 40.0, 'default': true},
          {'name': '2 chapatis (80g)', 'grams': 80.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },

      // ===== LENTILS & LEGUMES (DRY) =====
      {
        'ingredient': Ingredient(
          name: 'Toor Dal (dry)',
          calories: 343,
          protein: 22,
          carbs: 63,
          fats: 1,
          fiber: 15,
        ),
        'servings': [
          {'name': '1/4 cup (50g)', 'grams': 50.0, 'default': true},
          {'name': '1/2 cup (100g)', 'grams': 100.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Moong Dal (dry)',
          calories: 347,
          protein: 24,
          carbs: 63,
          fats: 1,
          fiber: 16,
        ),
        'servings': [
          {'name': '1/4 cup (50g)', 'grams': 50.0, 'default': true},
          {'name': '1/2 cup (100g)', 'grams': 100.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Chana (dry)',
          calories: 364,
          protein: 19,
          carbs: 61,
          fats: 6,
          fiber: 17,
        ),
        'servings': [
          {'name': '1/4 cup (50g)', 'grams': 50.0, 'default': true},
          {'name': '1/2 cup (100g)', 'grams': 100.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Kala Chana (dry)',
          calories: 378,
          protein: 21,
          carbs: 63,
          fats: 6,
          fiber: 18,
        ),
        'servings': [
          {'name': '1/4 cup (50g)', 'grams': 50.0, 'default': true},
          {'name': '1/2 cup (100g)', 'grams': 100.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'Green Peas (raw)',
          calories: 81,
          protein: 5,
          carbs: 14,
          fats: 0.4,
          fiber: 5,
        ),
        'servings': [
          {'name': '1 cup (145g)', 'grams': 145.0, 'default': true},
          {'name': '1/2 cup (72g)', 'grams': 72.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
      {
        'ingredient': Ingredient(
          name: 'White Peas (dry)',
          calories: 341,
          protein: 25,
          carbs: 60,
          fats: 1,
          fiber: 26,
        ),
        'servings': [
          {'name': '1/4 cup (50g)', 'grams': 50.0, 'default': true},
          {'name': '1/2 cup (100g)', 'grams': 100.0, 'default': false},
          {'name': '100g', 'grams': 100.0, 'default': false},
        ]
      },
    ];

    // Insert all ingredients with their serving sizes
    for (var data in ingredientsData) {
      final ingredient = data['ingredient'] as Ingredient;
      final servings = data['servings'] as List<Map<String, dynamic>>;

      // Create the ingredient
      final ingredientId = await db.createIngredient(ingredient);

      // Create serving sizes for this ingredient
      for (var servingData in servings) {
        final servingSize = ServingSize(
          ingredientId: ingredientId,
          name: servingData['name'] as String,
          grams: servingData['grams'] as double,
          isDefault: servingData['default'] as bool,
        );
        await db.createServingSize(servingSize);
      }
    }
  }
}

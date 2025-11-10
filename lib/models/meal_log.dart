enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }
}

class NutritionSnapshot {
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final double fiber;

  NutritionSnapshot({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
  });

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'fiber': fiber,
    };
  }

  factory NutritionSnapshot.fromMap(Map<String, dynamic> map) {
    return NutritionSnapshot(
      calories: map['calories'] as double,
      protein: map['protein'] as double,
      carbs: map['carbs'] as double,
      fats: map['fats'] as double,
      fiber: map['fiber'] as double,
    );
  }
}

class MealLog {
  final int? id;
  final DateTime date;
  final MealType mealType;
  final int? recipeId;
  final int? ingredientId;
  final String itemName;
  final String? servingSizeName; // e.g., "1 medium banana", "1 cup"
  final double quantity; // How many of the serving size
  final double? gramsConsumed; // Total grams consumed (for tracking)
  final NutritionSnapshot nutrition;
  final DateTime createdAt;

  MealLog({
    this.id,
    required this.date,
    required this.mealType,
    this.recipeId,
    this.ingredientId,
    required this.itemName,
    this.servingSizeName,
    required this.quantity,
    this.gramsConsumed,
    required this.nutrition,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String().split('T')[0], // Store only date part
      'meal_type': mealType.name,
      'recipe_id': recipeId,
      'ingredient_id': ingredientId,
      'item_name': itemName,
      'serving_size_name': servingSizeName,
      'quantity': quantity,
      'grams_consumed': gramsConsumed,
      'calories': nutrition.calories,
      'protein': nutrition.protein,
      'carbs': nutrition.carbs,
      'fats': nutrition.fats,
      'fiber': nutrition.fiber,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MealLog.fromMap(Map<String, dynamic> map) {
    return MealLog(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      mealType: MealType.values.firstWhere((e) => e.name == map['meal_type']),
      recipeId: map['recipe_id'] as int?,
      ingredientId: map['ingredient_id'] as int?,
      itemName: map['item_name'] as String,
      servingSizeName: map['serving_size_name'] as String?,
      quantity: map['quantity'] as double,
      gramsConsumed: map['grams_consumed'] as double?,
      nutrition: NutritionSnapshot(
        calories: map['calories'] as double,
        protein: map['protein'] as double,
        carbs: map['carbs'] as double,
        fats: map['fats'] as double,
        fiber: map['fiber'] as double,
      ),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

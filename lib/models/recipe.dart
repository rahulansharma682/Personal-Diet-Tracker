class RecipeIngredient {
  final int ingredientId;
  final int? servingSizeId; // Which serving size was selected
  final double quantity; // How many of that serving size
  final String ingredientName;
  final String? servingSizeName; // For display (e.g., "1 medium banana")

  RecipeIngredient({
    required this.ingredientId,
    this.servingSizeId,
    required this.quantity,
    required this.ingredientName,
    this.servingSizeName,
  });

  Map<String, dynamic> toMap() {
    return {
      'ingredient_id': ingredientId,
      'serving_size_id': servingSizeId,
      'quantity': quantity,
    };
  }

  factory RecipeIngredient.fromMap(Map<String, dynamic> map) {
    return RecipeIngredient(
      ingredientId: map['ingredient_id'] as int,
      servingSizeId: map['serving_size_id'] as int?,
      quantity: map['quantity'] as double,
      ingredientName: map['ingredient_name'] as String? ?? '',
      servingSizeName: map['serving_size_name'] as String?,
    );
  }
}

class Recipe {
  final int? id;
  final String name;
  final List<RecipeIngredient> ingredients;
  final int servings;
  final DateTime createdAt;

  Recipe({
    this.id,
    required this.name,
    required this.ingredients,
    required this.servings,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'servings': servings,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Recipe.fromMap(Map<String, dynamic> map, List<RecipeIngredient> ingredients) {
    return Recipe(
      id: map['id'] as int?,
      name: map['name'] as String,
      servings: map['servings'] as int,
      ingredients: ingredients,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Recipe copyWith({
    int? id,
    String? name,
    List<RecipeIngredient>? ingredients,
    int? servings,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      ingredients: ingredients ?? this.ingredients,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

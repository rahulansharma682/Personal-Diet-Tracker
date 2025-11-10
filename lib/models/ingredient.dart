class Ingredient {
  final int? id;
  final String name;
  // All nutrition values are per 100g
  final double calories;
  final double protein; // in grams
  final double carbs; // in grams
  final double fats; // in grams
  final double fiber; // in grams
  final DateTime createdAt;

  Ingredient({
    this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'fiber': fiber,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create from Map
  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      id: map['id'] as int?,
      name: map['name'] as String,
      calories: map['calories'] as double,
      protein: map['protein'] as double,
      carbs: map['carbs'] as double,
      fats: map['fats'] as double,
      fiber: map['fiber'] as double,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Ingredient copyWith({
    int? id,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
    double? fiber,
    DateTime? createdAt,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      fiber: fiber ?? this.fiber,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

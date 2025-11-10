class ServingSize {
  final int? id;
  final int ingredientId;
  final String name; // e.g., "1 medium banana", "1 cup", "100g"
  final double grams; // gram equivalent
  final bool isDefault; // which one to show first

  ServingSize({
    this.id,
    required this.ingredientId,
    required this.name,
    required this.grams,
    this.isDefault = false,
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ingredient_id': ingredientId,
      'name': name,
      'grams': grams,
      'is_default': isDefault ? 1 : 0,
    };
  }

  // Create from Map
  factory ServingSize.fromMap(Map<String, dynamic> map) {
    return ServingSize(
      id: map['id'] as int?,
      ingredientId: map['ingredient_id'] as int,
      name: map['name'] as String,
      grams: map['grams'] as double,
      isDefault: (map['is_default'] as int) == 1,
    );
  }

  ServingSize copyWith({
    int? id,
    int? ingredientId,
    String? name,
    double? grams,
    bool? isDefault,
  }) {
    return ServingSize(
      id: id ?? this.id,
      ingredientId: ingredientId ?? this.ingredientId,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  String toString() => name;
}

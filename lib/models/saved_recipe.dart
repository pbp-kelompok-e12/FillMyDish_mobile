class SavedRecipe {
  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final String mealCategory;
  final bool isFavorite;

  const SavedRecipe({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.mealCategory,
    required this.isFavorite,
  });
  
  SavedRecipe copyWith({
  bool? isFavorite,
  String? mealCategory,
  }) {
    return SavedRecipe(
      id: id,
      name: name,
      description: description,
      imageUrl: imageUrl,
      mealCategory: mealCategory ?? this.mealCategory,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
  
  factory SavedRecipe.fromJson(Map<String, dynamic> json) {
    return SavedRecipe(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      mealCategory: json['meal_category'] ?? 'uncategorized',
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  
}
import 'recipe_detail.dart';

class SavedRecipe {
  static const categories = {
    'breakfast': 'Breakfast',
    'lunch': 'Lunch',
    'dinner': 'Dinner',
    'snack': 'Snack',
    'uncategorized': 'Uncategorized',
  };

  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final String mealCategory;
  final bool isFavorite;
  final List<Map<String, dynamic>> steps;
  final RecipeDetail? detail;

  const SavedRecipe({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.mealCategory,
    required this.isFavorite,
    this.steps = const [],
    this.detail,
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
      steps: steps,
      detail: detail,
    );
  }

  String get categoryLabel => categories[mealCategory] ?? mealCategory;

  factory SavedRecipe.fromJson(Map<String, dynamic> json) {
    return SavedRecipe(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      mealCategory: json['meal_category'] as String? ?? 'uncategorized',
      isFavorite: json['is_favorite'] as bool? ?? false,
      steps: (json['steps'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      detail: json['detail'] is Map<String, dynamic>
      ? RecipeDetail.fromJson(json['detail'])
      : null,
    );
  }
  
}



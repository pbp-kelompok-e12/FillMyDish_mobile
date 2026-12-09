import 'package:json_annotation/json_annotation.dart';

part 'meal_plan.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MealPlan {
  const MealPlan({
    this.id,
    required this.title,
    this.description = '',
    this.items = const [],
    this.recipeIds = const [],
    this.createdAt,
  });

  @JsonKey(includeToJson: false)
  final int? id;
  final String title;
  @JsonKey(defaultValue: '')
  final String description;
  @JsonKey(includeToJson: false)
  final List<MealPlanItem> items;
  @JsonKey(includeFromJson: false, includeToJson: true)
  final List<int> recipeIds;
  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  factory MealPlan.fromJson(Map<String, dynamic> json) =>
      _$MealPlanFromJson(json);

  Map<String, dynamic> toJson() => _$MealPlanToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MealPlanItem {
  const MealPlanItem({
    this.id,
    required this.order,
    required this.recipe,
  });

  @JsonKey(includeToJson: false)
  final int? id;
  final int order;
  final MealPlanRecipe recipe;

  factory MealPlanItem.fromJson(Map<String, dynamic> json) =>
      _$MealPlanItemFromJson(json);

  Map<String, dynamic> toJson() => _$MealPlanItemToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MealPlanRecipe {
  const MealPlanRecipe({
    required this.id,
    required this.name,
    this.description = '',
    this.imageUrl = '',
    this.mealCategory = 'uncategorized',
    this.isFavorite = false,
    this.sourceRecipeId,
  });

  final int id;
  final String name;
  @JsonKey(defaultValue: '')
  final String description;
  @JsonKey(defaultValue: '')
  final String imageUrl;
  @JsonKey(defaultValue: 'uncategorized')
  final String mealCategory;
  @JsonKey(defaultValue: false)
  final bool isFavorite;
  final int? sourceRecipeId;

  factory MealPlanRecipe.fromJson(Map<String, dynamic> json) =>
      _$MealPlanRecipeFromJson(json);

  Map<String, dynamic> toJson() => _$MealPlanRecipeToJson(this);
}

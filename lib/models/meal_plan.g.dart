// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MealPlan _$MealPlanFromJson(Map<String, dynamic> json) => MealPlan(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => MealPlanItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$MealPlanToJson(MealPlan instance) => <String, dynamic>{
  'title': instance.title,
  'description': instance.description,
  'recipe_ids': instance.recipeIds,
};

MealPlanItem _$MealPlanItemFromJson(Map<String, dynamic> json) => MealPlanItem(
  id: (json['id'] as num?)?.toInt(),
  order: (json['order'] as num).toInt(),
  recipe: MealPlanRecipe.fromJson(json['recipe'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MealPlanItemToJson(MealPlanItem instance) =>
    <String, dynamic>{
      'order': instance.order,
      'recipe': instance.recipe.toJson(),
    };

MealPlanRecipe _$MealPlanRecipeFromJson(Map<String, dynamic> json) =>
    MealPlanRecipe(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      mealCategory: json['meal_category'] as String? ?? 'uncategorized',
      isFavorite: json['is_favorite'] as bool? ?? false,
      sourceRecipeId: (json['source_recipe_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MealPlanRecipeToJson(MealPlanRecipe instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'image_url': instance.imageUrl,
      'meal_category': instance.mealCategory,
      'is_favorite': instance.isFavorite,
      'source_recipe_id': instance.sourceRecipeId,
    };

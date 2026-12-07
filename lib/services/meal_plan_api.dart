import 'dart:convert';

import 'package:fillmydish_mobile/models/meal_plan.dart';
import 'package:fillmydish_mobile/services/api_client.dart';

/// API operations for meal plans exposed by the Django backend.
class MealPlanApi {
  MealPlanApi(this._client);

  final ApiClient _client;

  static const _collectionPath = '/api/meal-plans/';

  Future<List<MealPlan>> getMealPlans({required String token}) async {
    final response = await _client.get(_collectionPath, token: token);
    final plans = jsonDecode(response.body) as List<dynamic>;
    return plans
        .map((plan) => MealPlan.fromJson(plan as Map<String, dynamic>))
        .toList();
  }

  Future<MealPlan> getMealPlan(int id, {required String token}) async {
    final response = await _client.get(
      '$_collectionPath$id/',
      token: token,
    );
    return MealPlan.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<MealPlan> createMealPlan({
    required String title,
    required String description,
    required List<int> recipeIds,
    required String token,
  }) async {
    final response = await _client.post(
      _collectionPath,
      token: token,
      body: {
        'title': title,
        'description': description,
        'recipe_ids': recipeIds,
      },
    );
    return MealPlan.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<MealPlan> updateMealPlan({
    required int id,
    required String title,
    required String description,
    required String token,
    List<int>? recipeIds,
  }) async {
    final body = <String, dynamic>{
      'title': title,
      'description': description,
      if (recipeIds != null) 'recipe_ids': recipeIds,
    };
    final response = await _client.patch(
      '$_collectionPath$id/',
      token: token,
      body: body,
    );
    return MealPlan.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteMealPlan(int id, {required String token}) async {
    await _client.delete('$_collectionPath$id/', token: token);
  }
}

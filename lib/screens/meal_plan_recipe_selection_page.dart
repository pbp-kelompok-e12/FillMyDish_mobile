import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/meal_plan.dart';
import '../services/api_client.dart';
import '../services/meal_plan_api.dart';
import '../theme/app_colors.dart';

class MealPlanRecipeSelectionPage extends StatefulWidget {
  const MealPlanRecipeSelectionPage({
    super.key,
    required this.title,
    required this.description,
    required this.token,
    required this.mealPlanApi,
    required this.apiClient,
  });

  final String title;
  final String description;
  final String token;
  final MealPlanApi mealPlanApi;
  final ApiClient apiClient;

  @override
  State<MealPlanRecipeSelectionPage> createState() =>
      _MealPlanRecipeSelectionPageState();
}

class _MealPlanRecipeSelectionPageState
    extends State<MealPlanRecipeSelectionPage> {
  List<_SavedRecipeOption> _recipes = [];
  final Set<int> _selectedRecipeIds = {};
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await widget.apiClient.get(
        '/api/saved-recipes/',
        token: widget.token,
      );
      final recipes = jsonDecode(response.body) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _recipes = recipes
            .map(
              (recipe) => _SavedRecipeOption.fromJson(
                recipe as Map<String, dynamic>,
              ),
            )
            .toList();
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _errorText(error);
        _isLoading = false;
      });
    }
  }

  Future<void> _savePlan() async {
    if (_selectedRecipeIds.isEmpty || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final plan = await widget.mealPlanApi.createMealPlan(
        title: widget.title,
        description: widget.description,
        recipeIds: _selectedRecipeIds.toList(),
        token: widget.token,
      );
      if (mounted) Navigator.pop(context, plan);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorText(error))),
      );
      setState(() => _isSaving = false);
    }
  }

  String _errorText(Object error) {
    if (error is ApiException) return 'Request failed: ${error.message}';
    if (error is NetworkException) return error.message;
    return 'Could not load saved recipes.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary2,
        foregroundColor: Colors.white,
        title: const Text('Add Recipes to Meal Plan'),
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _selectedRecipeIds.isEmpty || _isSaving || _isLoading
              ? null
              : _savePlan,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary1,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('Save Meal Plan (${_selectedRecipeIds.length})'),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: _loadRecipes, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_recipes.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'You have no saved recipes yet. Save a recipe first, then come back to create this meal plan.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _recipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final recipe = _recipes[index];
        final isSelected = _selectedRecipeIds.contains(recipe.id);
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF4E5E58),
            borderRadius: BorderRadius.circular(8),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              SizedBox(
                width: 104,
                height: 104,
                child: recipe.imageUrl.isEmpty
                    ? const ColoredBox(
                        color: Color(0xFFF3F5F4),
                        child: Icon(Icons.restaurant, size: 36),
                      )
                    : Image.network(
                        recipe.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: Color(0xFFF3F5F4),
                          child: Icon(Icons.broken_image_outlined, size: 32),
                        ),
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recipe.description.isEmpty
                            ? recipe.mealCategory
                            : recipe.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton(
                  onPressed: () => setState(() {
                    if (isSelected) {
                      _selectedRecipeIds.remove(recipe.id);
                    } else {
                      _selectedRecipeIds.add(recipe.id);
                    }
                  }),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary1,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isSelected ? 'Added' : 'Add'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedRecipeOption {
  const _SavedRecipeOption({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.mealCategory,
  });

  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final String mealCategory;

  factory _SavedRecipeOption.fromJson(Map<String, dynamic> json) {
    return _SavedRecipeOption(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      mealCategory: json['meal_category'] as String? ?? 'uncategorized',
    );
  }
}

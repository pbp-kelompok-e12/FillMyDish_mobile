import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/saved_recipe.dart';
import '../widgets/saved_recipe_card.dart';
import '../theme/app_colors.dart';
import 'details_page.dart';
import '../models/recipe_detail.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_state.dart';
import '../services/saved_recipe_service.dart';

class SavedRecipePage extends StatefulWidget {
  const SavedRecipePage({super.key});

  @override
  State<SavedRecipePage> createState() => _SavedRecipePageState();
}

class _SavedRecipePageState extends State<SavedRecipePage> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  SavedRecipe? _selectedRecipe;

  final List<String> _categories = [
    'All',
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Uncategorized',
  ];

  List<SavedRecipe> _recipes = [];

  bool _isLoading = true;
  bool _deleting = false;
  String? _errorMessage;

  late SavedRecipeService _service;

  void _showError(Object error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          SavedRecipeService.errorMessage(error),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    _service = SavedRecipeService(
      context.read<AuthState>(),
    );

    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final recipes = await _service.list();

      if (!mounted) return;

      setState(() {
        _recipes = recipes;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = SavedRecipeService.errorMessage(error);
        _isLoading = false;
      });

      debugPrint(error.toString());
    }
  }

  List<SavedRecipe> get _filteredRecipes {
    return _recipes.where((recipe) {
      final matchesSearch = recipe.name.toLowerCase().contains(
        _searchQuery.toLowerCase().trim(),
      );

      final matchesCategory =
          _selectedCategory == 'All' ||
          recipe.mealCategory.toLowerCase() == _selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> _toggleFavorite(SavedRecipe recipe) async {
    try {
      final updatedRecipe = await _service.update(
        recipe.id,
        {
          'is_favorite': !recipe.isFavorite,
        },
      );

      if (!mounted) return;

      final index = _recipes.indexWhere(
        (item) => item.id == recipe.id,
      );

      if (index == -1) return;

      setState(() {
        _recipes[index] = updatedRecipe;
      });
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _editRecipe(SavedRecipe recipe) async {
    final editedRecipe = await showDialog<SavedRecipe>(
      context: context,
      builder: (context) {
        return EditSavedRecipePage(
          recipe: recipe,
        );
      },
    );

    if (!mounted || editedRecipe == null) return;

    try {
      final updatedRecipe = await _service.update(
        recipe.id,
        {
          'meal_category': editedRecipe.mealCategory,
        },
      );

      if (!mounted) return;

      final index = _recipes.indexWhere(
        (item) => item.id == recipe.id,
      );

      if (index == -1) return;

      setState(() {
        _recipes[index] = updatedRecipe;
      });
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _deleteRecipe(SavedRecipe recipe) async {
    if (_deleting) return;
    setState(() => _deleting = true);

    try {
      final confirmed = await confirmDeleteRecipe(context, recipe.name);
      if (!mounted || !confirmed) return;

      await _service.delete(recipe.id);
      if (!mounted) return;

      setState(() {
        _recipes.removeWhere((item) => item.id == recipe.id);
        if (_selectedRecipe?.id == recipe.id) {
          _selectedRecipe = null;
        }
      });
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _openDetail(SavedRecipe recipe) {
    setState(() {
      _selectedRecipe = recipe;
    });
  }

  void _closeDetail() {
    setState(() {
      _selectedRecipe = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadRecipes,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final selectedRecipe = _selectedRecipe;

    if (selectedRecipe != null) {
      final sourceDetail = selectedRecipe.detail;
      final detail = RecipeDetail(
        id: sourceDetail?.id ?? selectedRecipe.id,
        title: sourceDetail?.title ?? selectedRecipe.name,
        image: sourceDetail?.image ?? selectedRecipe.imageUrl,
        summary: sourceDetail?.summary ?? selectedRecipe.description,
        source: sourceDetail?.source ?? '',
        nutrients: sourceDetail?.nutrients ?? const [],
        steps: sourceDetail?.steps ??
            selectedRecipe.steps.map(RecipeStep.fromJson).toList(),
        alreadySaved: true,
        savedRecipeId: selectedRecipe.id,
      );

      return RecipeDetailPage(
        recipe: detail,
        isLoggedIn: true,
        saving: _deleting,

        onBack: _closeDetail,
        onViewSaved: _closeDetail,

        onOpenSource: (url) => launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        ),
      );
    }

    final filteredRecipes = _filteredRecipes;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.filterBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.filterText),
          ),

          child: Column(
            children: [
              TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search Saved Recipe',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    final isSelected = _selectedCategory == category;

                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: AppColors.filterText,
                        backgroundColor: AppColors.filterBackground,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? Colors.white
                              : AppColors.filterText,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filteredRecipes.isEmpty
              ? const Center(child: Text('No recipes found.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: filteredRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = filteredRecipes[index];

                    return GestureDetector(
                      key: ValueKey(recipe.id),

                      onTap: () => _openDetail(recipe),

                      child: SavedRecipeCard(
                        recipe: recipe,
                        onFavorite: () => _toggleFavorite(recipe),
                        onEdit: () => _editRecipe(recipe),
                        onDelete: () => _deleteRecipe(recipe),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class EditSavedRecipePage extends StatefulWidget {
  final SavedRecipe recipe;

  const EditSavedRecipePage({
    super.key,
    required this.recipe,
  });

  @override
  State<EditSavedRecipePage> createState() =>
      _EditSavedRecipePageState();
}

class _EditSavedRecipePageState
    extends State<EditSavedRecipePage> {
  late String _mealCategory;

  final List<String> _categories = [
    'breakfast',
    'lunch',
    'dinner',
    'snack',
    'uncategorized',
  ];

  @override
  void initState() {
    super.initState();

    _mealCategory = widget.recipe.mealCategory;
  }

  void _saveChanges() {
    final updatedRecipe = widget.recipe.copyWith(
      mealCategory: _mealCategory,
    );

    Navigator.pop(context, updatedRecipe);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.secondary,

      title: const Text(
        'Edit Saved Recipe',
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.recipe.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(widget.recipe.description),

            const SizedBox(height: 16),

            const Text(
              'Meal Category',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _categories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _mealCategory == category,
                  onSelected: (_) {
                    setState(() {
                      _mealCategory = category;
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: _saveChanges,
          child: const Text('Save'),
        ),
      ],
    );
  }

}

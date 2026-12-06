import 'package:flutter/material.dart';

import '../models/saved_recipe.dart';
import '../widgets/saved_recipe_card.dart';
import '../theme/app_colors.dart';
import 'recipe_detail_page.dart';
import 'edit_saved_recipe_page.dart';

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

  final List<SavedRecipe> _recipes = [
    SavedRecipe(
      id: 1,
      name: 'Nasi Goreng',
      description: 'Indonesian fried rice',
      imageUrl: '',
      mealCategory: 'breakfast',
      isFavorite: true,
    ),
    SavedRecipe(
      id: 2,
      name: 'Chicken Rice',
      description: 'Delicious chicken rice',
      imageUrl: '',
      mealCategory: 'lunch',
      isFavorite: false,
    ),
    SavedRecipe(
      id: 3,
      name: 'Pasta',
      description: 'Italian pasta',
      imageUrl: '',
      mealCategory: 'dinner',
      isFavorite: false,
    ),
    SavedRecipe(
      id: 4,
      name: 'Fruit Salad',
      description: 'Fresh fruit salad',
      imageUrl: '',
      mealCategory: 'snack',
      isFavorite: false,
    ),
  ];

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

  void _toggleFavorite(SavedRecipe recipe) {
    final index = _recipes.indexWhere((item) => item.id == recipe.id);

    if (index == -1) return;

    setState(() {
      _recipes[index] = _recipes[index].copyWith(
        isFavorite: !_recipes[index].isFavorite,
      );
    });
  }

  Future<void> _editRecipe(SavedRecipe recipe) async {
    final updatedRecipe = await showDialog<SavedRecipe>(
      context: context,
      builder: (context) {
        return EditSavedRecipePage(
          recipe: recipe,
        );
      },
    );

    if (!mounted || updatedRecipe == null) return;

    final index = _recipes.indexWhere(
      (item) => item.id == recipe.id,
    );

    if (index == -1) return;

    setState(() {
      _recipes[index] = updatedRecipe;
    });
  }

 Future<void> _deleteRecipe(SavedRecipe recipe) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Delete Recipe?'),

        content: Text(
          'Remove ${recipe.name} from saved recipes?',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  if (!mounted) return;

  if (confirmed == true) {
    setState(() {
      _recipes.removeWhere(
        (item) => item.id == recipe.id,
      );
    });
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
  final selectedRecipe = _selectedRecipe;

  if (selectedRecipe != null) {
    return RecipeDetailPage(
      recipe: selectedRecipe,
      onBack: _closeDetail,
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

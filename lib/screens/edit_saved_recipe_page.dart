import 'package:flutter/material.dart';
import '../models/saved_recipe.dart';
import '../theme/app_colors.dart';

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
import 'package:flutter/material.dart';

import '../models/meal_plan.dart';
import '../theme/app_colors.dart';

class MealPlanDetailPage extends StatelessWidget {
  const MealPlanDetailPage({super.key, required this.plan});

  final MealPlan plan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary2,
        foregroundColor: Colors.white,
        title: const Text('Meal Plan'),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg.png'),
            fit: BoxFit.none,
            repeat: ImageRepeat.repeat,
            alignment: Alignment.topLeft,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Meal Plan',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: const Color(0xFF8A2C25),
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  plan.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primary1,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  plan.description.isEmpty ? 'Description' : plan.description,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: plan.items.isEmpty
                      ? _buildEmptyMealList(context)
                      : _buildMealGrid(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyMealList(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF7B8F88),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'There are no meals in this plan yet.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }

  Widget _buildMealGrid() {
    return GridView.builder(
      itemCount: plan.items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) => _MealPlanRecipeCard(
        recipe: plan.items[index].recipe,
      ),
    );
  }
}

class _MealPlanRecipeCard extends StatefulWidget {
  const _MealPlanRecipeCard({required this.recipe});

  final MealPlanRecipe recipe;

  @override
  State<_MealPlanRecipeCard> createState() => _MealPlanRecipeCardState();
}

class _MealPlanRecipeCardState extends State<_MealPlanRecipeCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _isHovered ? const Color(0xFF7B8F88) : const Color(0xFF4E5E58),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildRecipeImage(recipe)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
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
                  const SizedBox(height: 3),
                  Text(
                    recipe.description.isEmpty
                        ? recipe.mealCategory
                        : recipe.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeImage(MealPlanRecipe recipe) {
    if (recipe.imageUrl.isEmpty) {
      return Container(
        color: const Color(0xFFF3F5F4),
        alignment: Alignment.center,
        child: const Icon(
          Icons.restaurant,
          size: 42,
          color: AppColors.textSecondary,
        ),
      );
    }

    return Image.network(
      recipe.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFFF3F5F4),
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image_outlined,
          size: 36,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_plan.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../services/meal_plan_api.dart';
import '../theme/app_colors.dart';
import 'meal_plan_form_page.dart';
import 'meal_plan_recipe_selection_page.dart';

class MealPlanDetailPage extends StatefulWidget {
  const MealPlanDetailPage({super.key, required this.plan, this.onPlanUpdated});

  final MealPlan plan;
  final ValueChanged<MealPlan>? onPlanUpdated;

  @override
  State<MealPlanDetailPage> createState() => _MealPlanDetailPageState();
}

class _MealPlanDetailPageState extends State<MealPlanDetailPage> {
  late MealPlan _plan;
  late final MealPlanApi _mealPlanApi;
  late final ApiClient _apiClient;
  String? _token;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _plan = widget.plan;
    final auth = context.read<AuthState>();
    _apiClient = auth.apiClient;
    _mealPlanApi = MealPlanApi(_apiClient);
    _token = auth.token;
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    final id = _plan.id;
    final token = _token;
    if (id == null || token == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not identify this meal plan.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final plan = await _mealPlanApi.getMealPlan(id, token: token);
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _isLoading = false;
      });
      widget.onPlanUpdated?.call(plan);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _errorText(error);
        _isLoading = false;
      });
    }
  }

  String _errorText(Object error) {
    if (error is ApiException) return 'Request failed: ${error.message}';
    if (error is NetworkException) return error.message;
    return 'Could not load this meal plan.';
  }

  Future<void> _editPlan() async {
    final updatedPlan = await Navigator.of(context).push<MealPlan>(
      MaterialPageRoute(builder: (_) => MealPlanFormPage(plan: _plan)),
    );

    if (updatedPlan == null || !mounted) return;
    setState(() => _plan = updatedPlan);
    widget.onPlanUpdated?.call(updatedPlan);
  }

  Future<void> _editMeals() async {
    final token = _token;
    if (token == null) return;

    final updatedPlan = await Navigator.of(context).push<MealPlan>(
      MaterialPageRoute(
        builder: (_) => MealPlanRecipeSelectionPage(
          title: _plan.title,
          description: _plan.description,
          token: token,
          mealPlanApi: _mealPlanApi,
          apiClient: _apiClient,
          existingPlan: _plan,
          initialSelectedRecipeIds: _plan.items
              .map((item) => item.recipe.id)
              .toList(),
        ),
      ),
    );

    if (updatedPlan == null || !mounted) return;
    setState(() => _plan = updatedPlan);
    widget.onPlanUpdated?.call(updatedPlan);
  }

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
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? _buildErrorState()
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Meal Plan',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: const Color(0xFF8A2C25),
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _plan.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _plan.description.isEmpty
                            ? 'Description'
                            : _plan.description,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _editPlan,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit Your Plan'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _editMeals,
                          icon: const Icon(Icons.restaurant_menu),
                          label: const Text('Edit Meal List'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _plan.items.isEmpty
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(onPressed: _loadPlan, child: const Text('Retry')),
          ],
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
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildMealGrid() {
    return GridView.builder(
      itemCount: _plan.items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) =>
          _MealPlanRecipeCard(recipe: _plan.items[index].recipe),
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

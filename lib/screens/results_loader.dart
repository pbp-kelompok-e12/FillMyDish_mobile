import 'package:fillmydish_mobile/screens/details_loader.dart';
import 'package:flutter/material.dart';
import 'package:fillmydish_mobile/models/recipe_summary.dart';
import 'package:fillmydish_mobile/screens/recipe_finder_page.dart';
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:fillmydish_mobile/screens/results_page.dart';
import 'package:provider/provider.dart';

class ResultsLoader extends StatefulWidget {
  const ResultsLoader({super.key, required this.query});
  final RecipeSearchQuery query;
  
  @override
  State<ResultsLoader> createState() => _ResultsLoaderState();
}

class _ResultsLoaderState extends State<ResultsLoader> {
  bool _loading = true;
  String? _error;
  List<RecipeSummary> _recipes = [];

  @override
  void initState() {
    super.initState();
    _load(); // start the request as soon as the screen opens
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    final token = context.read<AuthState>().token;
    try {
      final recipes = await api.searchRecipes(widget.query, token: token!);
      if (mounted) setState(() => _recipes = recipes);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = 'Search failed (${e.statusCode}).');
    } on NetworkException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResultsPage(
      ingredients: widget.query.ingredients,
      recipes: _recipes,
      error: _error,
      loading: _loading,
      onRecipeTap: (recipe) async {
        final viewSaved = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => RecipeDetailLoader(
              recipeId: recipe.id,
            ),
          ),
        );

        if (viewSaved == true && context.mounted) {
          Navigator.of(context).pop(true);
        }
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/recipe_detail.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../services/saved_recipe_service.dart';
import '../widgets/auth_guard.dart';
import 'details_page.dart';

class RecipeDetailLoader extends StatefulWidget {
  const RecipeDetailLoader({
    super.key,
    required this.recipeId,
  });

  final int recipeId;

  @override
  State<RecipeDetailLoader> createState() =>
      _RecipeDetailLoaderState();
}

class _RecipeDetailLoaderState
    extends State<RecipeDetailLoader> {
  bool _loading = true;
  bool _saving = false;

  String? _error;
  RecipeDetail? _recipe;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Mengambil detail resep dari backend
  Future<void> _load() async {
    final api = context.read<ApiClient>();
    final token = context.read<AuthState>().token;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final recipe = await api.fetchRecipeDetail(
        widget.recipeId,
        token: token,
      );

      if (!mounted) return;

      setState(() {
        _recipe = recipe;
      });
    } on ApiException catch (e) {
<<<<<<< HEAD
      if (!mounted) return;

      setState(() {
        _error = e.statusCode == 404
            ? 'Recipe not found.'
            : 'Fetch details failed (${e.statusCode}).';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
=======
      if (mounted) {
        setState(
          () => _error = e.statusCode == 404
              ? 'Could not find recipe with id ${widget.recipeId}.'
              : 'Fetch details failed (${e.statusCode}).',
        );
      }
    } on NetworkException catch (e) {
      if (mounted) setState(() => _error = e.message);
>>>>>>> origin/dev
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Menyimpan resep ke Saved Recipe.
  Future<void> _save() async {
    final recipe = _recipe;
    final auth = context.read<AuthState>();
    if (_saving || recipe == null || recipe.alreadySaved || !auth.isLoggedIn) {
      return;
    }

    setState(() => _saving = true);

    try {
      await SavedRecipeService(auth).saveFromFinder(recipe.id);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recipe saved successfully!')),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(SavedRecipeService.errorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RecipeDetailPage(
      recipe: _recipe,
      error: _error,
      loading: _loading,
      saving: _saving,
      isLoggedIn: context.watch<AuthState>().isLoggedIn,

      onSave: _save,
      onViewSaved: () => Navigator.of(context).pop(true),

      onLogin: () async {
        final ok = await ensureLoggedIn(context);

        if (ok && mounted) {
          _load();
        }
      },

      onOpenSource: (url) =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }
}

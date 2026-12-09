import 'package:fillmydish_mobile/models/recipe_detail.dart';
import 'package:fillmydish_mobile/widgets/auth_guard.dart';
import 'package:flutter/material.dart';
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:fillmydish_mobile/screens/details_page.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class RecipeDetailLoader extends StatefulWidget {
  const RecipeDetailLoader({super.key, required this.recipeId});
  final int recipeId;

  @override
  State<RecipeDetailLoader> createState() => _RecipeDetailLoaderState();
}

class _RecipeDetailLoaderState extends State<RecipeDetailLoader> {
  bool _loading = true;
  String? _error;
  RecipeDetail? _recipe;
  @override
  void initState() {
    super.initState();
    _load(); // start the request as soon as the screen opens
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    final token = context.read<AuthState>().token;
    // TODO for saving
    // setState(() {
    //   _error = null;
    //   if (showSpinner) _loading = true;
    // });
    try {
      final recipe = await api.fetchRecipeDetail(widget.recipeId, token: token);
      if (mounted) setState(() => _recipe = recipe);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _error = e.statusCode == 404
              ? 'Could not find recipe with id ${widget.recipeId}.'
              : 'Fetch details failed (${e.statusCode}).',
        );
      }
    } on NetworkException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RecipeDetailPage(
      recipe: _recipe,
      error: _error,
      loading: _loading,
      isLoggedIn: context.watch<AuthState>().isLoggedIn,
      // TODO
      //saving: _saving,
      //onSave: _save,
      onLogin: () async {
        final ok = await ensureLoggedIn(context);
        if (ok && mounted) _load();
      },
      onViewSaved: () {
        // pop back to AppScaffold and select the Saved tab
      },
      onOpenSource: (url) =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }
}

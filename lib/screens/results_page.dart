import 'package:material_ui/material_ui.dart';

import '../models/recipe_summary.dart';
import '../theme/app_colors.dart';

/// Colors taken from the web results page (results.css).
class _ResultsColors {
  static const Color card = Color(0xFF6E8B82);
  static const Color cardText = Color(0xFFF1F5F4);
  static const Color imageBg = Color(0xFFF1F5F4);
  static const Color statusText = Color(0xFF3D3200);
}

class ResultsPage extends StatelessWidget {
  const ResultsPage({
    super.key,
    required this.ingredients,
    this.recipes = const [],
    this.error,
    this.loading = false,
    this.onRecipeTap,
  });

  final List<String> ingredients;
  final List<RecipeSummary> recipes;
  final String? error;
  final bool loading;
  final ValueChanged<RecipeSummary>? onRecipeTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Same header as AppScaffold; the back arrow is added automatically.
      appBar: AppBar(
        backgroundColor: AppColors.primary2,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FillMyDish',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
            Text(
              'Results',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          // Same tiled ingredient pattern as the rest of the app.
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/bg.png'),
              scale: 4.0,
              fit: BoxFit.none,
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: _buildContent(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary1),
        ),
      );
    }
    // Same order as the template: error, no ingredients, no recipes, grid.
    if (error != null && error!.isNotEmpty) {
      return _StatusBox(message: error!, isAlert: true);
    }
    if (ingredients.isEmpty) {
      return const _StatusBox(message: 'No ingredients were entered.');
    }
    if (recipes.isEmpty) {
      return _StatusBox(
        message: 'No recipes found for ${ingredients.join(', ')}.',
      );
    }
    return _buildGrid();
  }

  Widget _buildGrid() {
    const gap = 16.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Web breakpoints: 1 column under 600, 2 under 1024, otherwise 3.
        final width = constraints.maxWidth;
        final columns = width < 600 ? 1 : (width < 1024 ? 2 : 3);
        final cellWidth = (width - gap * (columns - 1)) / columns;

        final rows = <Widget>[];
        for (var i = 0; i < recipes.length; i += columns) {
          final chunk = recipes.skip(i).take(columns).toList();
          rows.add(
            // Cards in a row share the height of the tallest one, like the
            // web's CSS grid.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < columns; j++) ...[
                    if (j > 0) const SizedBox(width: gap),
                    Expanded(
                      child: j < chunk.length
                          ? _RecipeCard(
                              recipe: chunk[j],
                              width: cellWidth,
                              onTap: onRecipeTap == null
                                  ? null
                                  : () => onRecipeTap!(chunk[j]),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
          if (i + columns < recipes.length) {
            rows.add(const SizedBox(height: gap));
          }
        }

        return Column(children: rows);
      },
    );
  }
}

/// Yellow box used for errors and "nothing found" messages.
class _StatusBox extends StatelessWidget {
  const _StatusBox({required this.message, this.isAlert = false});

  final String message;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: isAlert,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message,
          style: const TextStyle(
            fontSize: 17.6,
            fontWeight: FontWeight.w700,
            color: _ResultsColors.statusText,
          ),
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.width, this.onTap});

  final RecipeSummary recipe;

  /// Width of the card, usedh for the proportional padding below.
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // The web pads the card in % of its width so it looks the same at any
    // size: 9.3% 10.4% 7%.
    final padding = EdgeInsets.fromLTRB(
      width * 0.104,
      width * 0.093,
      width * 0.104,
      width * 0.07,
    );

    return Material(
      color: _ResultsColors.card,
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: const Color(0x33000000),
        highlightColor: const Color(0x1F000000),
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16.431 / 11.788,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: ColoredBox(
                    color: _ResultsColors.imageBg,
                    child: recipe.image.isEmpty
                        ? null
                        : Image.network(
                            recipe.image,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.fallback,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            semanticLabel: recipe.title,
                            // Keep the light placeholder if the image fails.
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint(
                                'Could not load image ${recipe.image}: $error',
                              );
                              return const Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: Color(0xFF71817B),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 17.6),
              Text(
                recipe.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 21.25,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: _ResultsColors.cardText,
                ),
              ),
              const SizedBox(height: 6.4),
              Text(
                recipe.plainSummary(),
                style: const TextStyle(
                  fontSize: 17.7,
                  fontWeight: FontWeight.w500,
                  color: _ResultsColors.cardText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

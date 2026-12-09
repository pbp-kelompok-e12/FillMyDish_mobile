import 'package:material_ui/material_ui.dart';

import '../models/recipe_detail.dart';
import '../theme/app_colors.dart';

/// Colors taken from the web details page (details.css).
class _DetailColors {
  static const Color card = Color(0xBF495E57); // rgba(73, 94, 87, 0.75)
  static const Color text = Color(0xFFF1F5F4);
  static const Color name = Color(0xFFF8F9FA);
  static const Color sourceButton = Color(0xCC720000); // rgba(114, 0, 0, 0.8)
  static const Color statusText = Color(0xFF3D3200);
}

/// Width of the number column in the steps list.
const double _listIndent = 28;

class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({
    super.key,
    this.recipe,
    this.error,
    this.loading = false,
    this.isLoggedIn = false,
    this.saving = false,
    this.onSave,
    this.onViewSaved,
    this.onLogin,
    this.onOpenSource,
    this.onBack,
  });

  final RecipeDetail? recipe;
  final String? error;
  final bool loading;

  final bool isLoggedIn;

  /// True while a save request is running; shows a spinner in the button.
  final bool saving;
  final VoidCallback? onSave;
  final VoidCallback? onViewSaved;
  final VoidCallback? onLogin;
  final VoidCallback? onBack;

  /// Opens the recipe's source website. Needs a package such as url_launcher;
  /// the Source button does nothing when this is null.
  final ValueChanged<String>? onOpenSource;

  @override
  Widget build(BuildContext context) {
    final header = AppBar(
      backgroundColor: AppColors.primary2,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      toolbarHeight: 80,
      primary: onBack == null,
      leading: onBack == null
          ? null
          : IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back',
            ),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FillMyDish',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
          ),
          Text(
            'Details',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );

    // Saved Recipe is embedded in AppScaffold to keep its bottom navbar.
    if (onBack != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 80, child: header),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: _buildContent(context),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: header,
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
                child: _buildContent(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary1),
        ),
      );
    }
    if (error != null && error!.isNotEmpty) {
      return _StatusBox(message: error!, isAlert: true);
    }
    final r = recipe;
    if (r == null) {
      return const _StatusBox(message: 'Recipe not found.');
    }
    return _buildArticle(context, r);
  }

  Widget _buildArticle(BuildContext context, RecipeDetail r) {
    // Web breakpoint: two columns from 1024px wide, one column below.
    final screenWidth = MediaQuery.of(context).size.width;
    final wide = screenWidth >= 1024;

    final description = r.plainSummary;

    final image = AspectRatio(
      aspectRatio: wide ? 26.25 / 19.75 : 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: Colors.white,
          child: r.image.isEmpty
              ? null
              : Image.network(
                  r.image,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  semanticLabel: r.title,
                  // Keep the white placeholder if the image fails to load.
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('Could not load image ${r.image}: $error');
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
    );

    final title = Text(
      r.title,
      style: TextStyle(
        fontSize: wide ? 44 : (screenWidth * 0.07).clamp(28.0, 42.0).toDouble(),
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: _DetailColors.name,
      ),
    );

    final saveActions = _saveButton(r);

    final desc = Text(
      description,
      style: TextStyle(
        fontSize: wide ? 20 : 16,
        fontWeight: FontWeight.w600,
        height: wide ? 1.5 : 1.6,
      ),
    );

    final nutrition = Semantics(
      label: 'Nutrition info',
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < r.nutrients.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: Text(
                r.nutrients[i].display,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );

    final steps = _Steps(steps: r.steps, fontSize: wide ? 20 : 16);

    final source = Align(
      alignment: Alignment.centerLeft,
      child: _pillButton(
        label: 'Source',
        background: _DetailColors.sourceButton,
        foreground: Colors.white,
        onPressed: onOpenSource == null ? null : () => onOpenSource!(r.source),
      ),
    );

    final hasSteps = r.steps.isNotEmpty;
    final hasNutrition = r.nutrients.isNotEmpty;
    final hasSource = r.source.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: wide
          ? const EdgeInsets.fromLTRB(48, 37, 48, 48)
          : const EdgeInsets.fromLTRB(20, 24, 20, 32),
      decoration: BoxDecoration(
        color: _DetailColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: _DetailColors.text),
        child: wide
            // Keep the save action directly below the image on every layout.
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 420,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        image,
                        const SizedBox(height: 16),
                        saveActions,
                        if (hasSteps) ...[const SizedBox(height: 34), steps],
                        if (hasSource) ...[const SizedBox(height: 24), source],
                      ],
                    ),
                  ),
                  const SizedBox(width: 44),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17.6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          title,
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            desc,
                          ],
                          if (hasNutrition) ...[
                            const SizedBox(height: 32),
                            nutrition,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              )
            // One column, in the same order as the web's mobile layout.
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  title,
                  const SizedBox(height: 20),
                  image,
                  const SizedBox(height: 16),
                  saveActions,
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    desc,
                  ],
                  if (hasNutrition) ...[const SizedBox(height: 20), nutrition],
                  if (hasSteps) ...[const SizedBox(height: 20), steps],
                  if (hasSource) ...[const SizedBox(height: 20), source],
                ],
              ),
      ),
    );
  }

  Widget _saveButton(RecipeDetail r) {
    final saved = isLoggedIn && r.alreadySaved;
    final label = !isLoggedIn
        ? 'Login to Save Recipe'
        : saved
        ? 'View Saved Recipes'
        : 'Save Recipe';

    return Align(
      alignment: Alignment.centerLeft,
      child: _pillButton(
        label: label,
        background: saved ? const Color(0xFFF5F7F8) : AppColors.secondary,
        foreground: const Color(0xFF45474B),
        onPressed: saving
            ? null
            : (!isLoggedIn ? onLogin : (saved ? onViewSaved : onSave)),
        busy: saving,
      ),
    );
  }

  /// Shared rounded button style for Save, View Saved and Source.
  Widget _pillButton({
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback? onPressed,
    bool busy = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        // Keep the same look while a request is running.
        disabledBackgroundColor: background,
        disabledForegroundColor: foreground,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: busy
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            )
          : Text(label),
    );
  }
}

/// Confirmation for deleting a recipe from the Saved Recipe list.
Future<bool> confirmDeleteRecipe(
  BuildContext context,
  String recipeName,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.primary1,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Delete Recipe?',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: Text(
        'Remove $recipeName from saved recipes?',
        style: const TextStyle(color: Colors.white),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary1,
            elevation: 0,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// The numbered "Steps:" list. Each step can list the ingredients it uses
/// under an "Ingredients:" heading, numbered from 1 again.
class _Steps extends StatelessWidget {
  const _Steps({required this.steps, required this.fontSize});

  final List<RecipeStep> steps;
  final double fontSize;

  Widget _numbered(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9.6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: _listIndent, child: Text('$number.')),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Steps:'),
          const SizedBox(height: 4),
          for (var i = 0; i < steps.length; i++) ...[
            _numbered(i + 1, steps[i].text),
            if (steps[i].ingredients.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.only(left: _listIndent),
                child: Text('Ingredients:'),
              ),
              for (var j = 0; j < steps[i].ingredients.length; j++)
                Padding(
                  padding: const EdgeInsets.only(left: _listIndent),
                  child: _numbered(j + 1, steps[i].ingredients[j]),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Yellow box used for errors and "not found" messages.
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
            color: _DetailColors.statusText,
          ),
        ),
      ),
    );
  }
}

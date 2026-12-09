import 'recipe_summary.dart' show stripHtml;

/// One line of the nutrition list, e.g. "Calories: 320 kcal".
class RecipeNutrient {
  const RecipeNutrient({
    required this.name,
    required this.amount,
    this.unit = '',
  });

  final String name;
  final double amount;
  final String unit;
  

  factory RecipeNutrient.fromJson(Map<String, dynamic> json) {
    return RecipeNutrient(
      name: (json['name'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] as String?) ?? '',
    );
  }

  /// "name: amount unit", with the amount rounded to 2 decimals.
  String get display {
    var amountText = amount.toStringAsFixed(2);
    // 12.50 -> 12.5, 12.00 -> 12
    amountText = amountText.replaceFirst(RegExp(r'\.?0+$'), '');
    return '$name: $amountText $unit'.trim();
  }
}

/// One cooking step and the ingredients it uses.
class RecipeStep {
  const RecipeStep({required this.text, this.ingredients = const []});

  final String text;
  final List<String> ingredients;

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    final raw = json['ingredients'];
    return RecipeStep(
      text: (json['step'] as String?) ?? '',
      ingredients: raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map((e) => e['name'])
              .whereType<String>()
              .toList()
          : const [],
    );
  }
}

/// A full recipe. Matches `GET /api/recipes/<id>/` (RecipeDetailSerializer).
class RecipeDetail {
  const RecipeDetail({
    required this.id,
    required this.title,
    this.image = '',
    this.summary = '',
    this.source = '',
    this.nutrients = const [],
    this.steps = const [],
    this.alreadySaved = false,
    this.savedRecipeId,
  });

  final int id;
  final String title;
  final String image;

  /// Raw summary from the API. It contains HTML, so display [plainSummary].
  final String summary;
  final String source;
  final List<RecipeNutrient> nutrients;
  final List<RecipeStep> steps;
  final int? savedRecipeId;

  /// Whether the logged-in user already saved this recipe. Always false for
  /// requests sent without a token.
  final bool alreadySaved;

  factory RecipeDetail.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) parse,
    ) {
      if (raw is! List) return const [];
      return raw.whereType<Map<String, dynamic>>().map(parse).toList();
    }

    return RecipeDetail(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? 'Untitled',
      image: (json['image'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      source: (json['source'] as String?) ?? '',
      nutrients: parseList(json['nutrients'], RecipeNutrient.fromJson),
      steps: parseList(json['steps'], RecipeStep.fromJson),
      alreadySaved: (json['already_saved'] as bool?) ?? false,
      savedRecipeId: json['saved_recipe_id'] as int?,
    );
  }

  /// Same as the web template's `summary|striptags`.
  String get plainSummary => stripHtml(summary).trim();
}
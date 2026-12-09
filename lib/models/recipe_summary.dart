/// Removes HTML tags and decodes the common entities. Same as Django's
/// `striptags` plus the entity decoding a browser does on the web.
String stripHtml(String html) {
  final text = html.replaceAll(RegExp(r'<[^>]*>'), '');
  return text
      .replaceAllMapped(
        RegExp(r'&#(\d+);'),
        (m) => String.fromCharCode(int.parse(m.group(1)!)),
      )
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
}

/// One recipe in the search results. Matches an item of the `recipes` list
/// returned by `GET /api/recipes/` (RecipeListSerializer).
class RecipeSummary {
  const RecipeSummary({
    required this.id,
    required this.title,
    this.image = '',
    this.summary = '',
    this.source = '',
  });

  final int id;
  final String title;
  final String image;

  /// Raw summary from the API. It contains HTML, so display [plainSummary].
  final String summary;
  final String source;

  factory RecipeSummary.fromJson(Map<String, dynamic> json) {
    return RecipeSummary(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? 'Untitled',
      image: (json['image'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      source: (json['source'] as String?) ?? '',
    );
  }

  /// Same as the web template's `summary|striptags|truncatewords:25`.
  /// Pass `maxWords: null` for no limit.
  String plainSummary({int? maxWords = 25}) {
    final text = stripHtml(summary);
    if (maxWords == null) return text.trim();

    final words = text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length <= maxWords) return words.join(' ');
    return '${words.take(maxWords).join(' ')} …';
  }
}

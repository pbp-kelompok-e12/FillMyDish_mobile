import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_guard.dart';

enum _ReviewSort {
  newest('Newest'),
  oldest('Oldest'),
  highestRated('Highest rated'),
  lowestRated('Lowest rated');

  const _ReviewSort(this.label);

  final String label;
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, this.apiClient});

  final ApiClient? apiClient;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  static const _path = '/api/review/';
  late final _api = widget.apiClient ?? ApiClient();
  Future<List<Review>>? _reviews;
  String? _token;
  bool _saving = false;
  bool _showMine = false;
  int _starFilter = 0;
  _ReviewSort _sort = _ReviewSort.newest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final token = Provider.of<AuthState>(context).token;
    if (_reviews == null || token != _token) {
      _token = token;
      _showMine = false;
      _reviews = _fetchReviews();
    }
  }

  @override
  void dispose() {
    if (widget.apiClient == null) _api.close();
    super.dispose();
  }

  Future<List<Review>> _fetchReviews() async {
    final response = await _api.get(_path, token: _token);
    final entries =
        jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return entries
        .map((entry) => Review.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<List<Review>> _reloadReviews() {
    final reload = _fetchReviews();
    setState(() {
      _reviews = reload;
    });
    return reload;
  }

  Future<void> _saveReview([Review? review]) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    final formKey = GlobalKey<FormState>();
    var message = review?.message ?? '';
    var rating = review?.rating ?? 5;
    var submitting = false;
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => PopScope(
          canPop: !submitting,
          child: AlertDialog(
            title: Text(review == null ? 'Write a review' : 'Edit review'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: review?.rating ?? 5,
                      decoration: const InputDecoration(labelText: 'Rating'),
                      items: [
                        for (var value = 1; value <= 5; value++)
                          DropdownMenuItem(
                            value: value,
                            child: Text('$value / 5'),
                          ),
                      ],
                      onChanged: submitting
                          ? null
                          : (value) => rating = value ?? rating,
                    ),
                    TextFormField(
                      initialValue: review?.message ?? '',
                      readOnly: submitting,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Review'),
                      onChanged: (value) => message = value,
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter a review.'
                          : null,
                    ),
                    if (error != null) Text(error!),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: submitting
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        if (submitting || !formKey.currentState!.validate()) {
                          return;
                        }
                        setDialogState(() {
                          submitting = true;
                          error = null;
                        });
                        final body = {
                          'message': message.trim(),
                          'rating': rating,
                        };
                        try {
                          if (review == null) {
                            await _api.post(_path, token: token, body: body);
                          } else {
                            await _api.patch(
                              '$_path${review.id}/',
                              token: token,
                              body: body,
                            );
                          }
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        } on Exception {
                          if (!dialogContext.mounted) return;
                          setDialogState(() {
                            submitting = false;
                            error = 'Could not save the review. Try again.';
                          });
                        }
                      },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && saved == true) _reloadReviews();
  }

  Future<void> _deleteReview(Review review) async {
    final token = context.read<AuthState>().token;
    if (token == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _mutate(
      () => _api.delete('$_path${review.id}/', token: token),
      'Could not delete the review.',
    );
  }

  Future<void> _mutate(
    Future<void> Function() request,
    String errorMessage,
  ) async {
    setState(() => _saving = true);
    try {
      await request();
      if (mounted) _reloadReviews();
    } on Exception catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  int _compareReviews(Review first, Review second) {
    final ratingOrder = switch (_sort) {
      _ReviewSort.newest || _ReviewSort.oldest => 0,
      _ReviewSort.highestRated => second.rating.compareTo(first.rating),
      _ReviewSort.lowestRated => first.rating.compareTo(second.rating),
    };
    if (ratingOrder != 0) return ratingOrder;

    final dateOrder = second.createdAt.compareTo(first.createdAt);
    final chronologicalOrder = dateOrder == 0
        ? second.id.compareTo(first.id)
        : dateOrder;
    return _sort == _ReviewSort.oldest
        ? -chronologicalOrder
        : chronologicalOrder;
  }

  @override
  Widget build(BuildContext context) {
    const filterDecoration = InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
    );

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary1),
            onPressed: _saving ? null : () => _saveReview(),
            icon: const Icon(Icons.add),
            label: const Text('Write a review'),
          ),
          if (_token != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All Reviews'),
                    selected: !_showMine,
                    onSelected: (_) => setState(() => _showMine = false),
                  ),
                  ChoiceChip(
                    label: const Text('My Reviews'),
                    selected: _showMine,
                    onSelected: (_) => setState(() => _showMine = true),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: DropdownButtonHideUnderline(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: 148,
                      child: InputDecorator(
                        decoration: filterDecoration.copyWith(
                          labelText: 'Rating',
                        ),
                        child: DropdownButton<int>(
                          value: _starFilter,
                          isDense: true,
                          isExpanded: true,
                          items: [
                            const DropdownMenuItem(
                              value: 0,
                              child: Text('All ratings'),
                            ),
                            for (var stars = 1; stars <= 5; stars++)
                              DropdownMenuItem(
                                value: stars,
                                child: Text(
                                  stars == 1 ? '1 star' : '$stars stars',
                                ),
                              ),
                          ],
                          onChanged: (stars) =>
                              setState(() => _starFilter = stars ?? 0),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 156,
                      child: InputDecorator(
                        decoration: filterDecoration.copyWith(
                          labelText: 'Sort by',
                        ),
                        child: DropdownButton<_ReviewSort>(
                          value: _sort,
                          isDense: true,
                          isExpanded: true,
                          items: [
                            for (final sort in _ReviewSort.values)
                              DropdownMenuItem(
                                value: sort,
                                child: Text(sort.label),
                              ),
                          ],
                          onChanged: (sort) {
                            if (sort != null) setState(() => _sort = sort);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Review>>(
              future: _reviews,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load reviews.'),
                        TextButton(
                          onPressed: _reloadReviews,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                final reviews =
                    snapshot.requireData
                        .where(
                          (review) =>
                              (!_showMine || review.isOwner) &&
                              (_starFilter == 0 ||
                                  review.rating == _starFilter),
                        )
                        .toList()
                      ..sort(_compareReviews);
                return RefreshIndicator(
                  onRefresh: () async {
                    final refresh = _reloadReviews();
                    try {
                      await refresh;
                    } catch (_) {
                      // FutureBuilder displays errors from the same future.
                    }
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      if (reviews.isEmpty && _starFilter != 0)
                        Column(
                          children: [
                            const Text('No reviews match this rating.'),
                            TextButton(
                              onPressed: () => setState(() => _starFilter = 0),
                              child: const Text('Clear rating filter'),
                            ),
                          ],
                        )
                      else if (reviews.isEmpty)
                        Center(
                          child: Text(
                            _showMine
                                ? 'You haven’t posted any reviews yet.'
                                : 'No reviews yet.',
                          ),
                        ),
                      for (final review in reviews)
                        Card(
                          color: AppColors.surface,
                          child: ListTile(
                            title: Text(review.author),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 18,
                                      color: AppColors.primary1,
                                    ),
                                    Text(
                                      '${review.rating}/5 · '
                                      '${MaterialLocalizations.of(context).formatCompactDate(review.createdAt)}',
                                    ),
                                  ],
                                ),
                                Text(review.message),
                              ],
                            ),
                            trailing: review.isOwner
                                ? PopupMenuButton<String>(
                                    enabled: !_saving,
                                    onSelected: (action) {
                                      if (action == 'edit') {
                                        _saveReview(review);
                                      } else {
                                        _deleteReview(review);
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import './results_loader.dart';

/// Colors taken from the web finder card (input.css).
class _FinderColors {
  static const Color label = Color(0xFF5C4B00);
  static const Color inputBg = Color(0xFFFFF6A8);
  static const Color inputBorder = Color(0xFFD9B800);
  static const Color inputText = Color(0xFF3D3200);
  static const Color hint = Color(0xCC7A6408); // #7a6408 at 80% opacity
}

/// What the user confirmed in the popup. Same data the web form submits as
/// the `ingredients`, `tools` and `exclude` comma-separated GET parameters.
class RecipeSearchQuery {
  const RecipeSearchQuery({
    required this.ingredients,
    this.tools = const [],
    this.exclude = const [],
  });

  final List<String> ingredients;
  final List<String> tools;
  final List<String> exclude;

  /// Query parameters for `GET /api/recipes/`. Empty lists are left out, like
  /// the web form, which disables empty hidden inputs before submitting.
  Map<String, String> toQueryParameters() => {
    'ingredients': ingredients.join(','),
    if (exclude.isNotEmpty) 'exclude': exclude.join(','),
    if (tools.isNotEmpty) 'tools': tools.join(','),
  };
}

/// One group of inputs (Ingredients, Exclude Ingredients or Tools): the
/// editable rows already committed, plus the "Add New ..." field at the end.
class _FieldGroup {
  _FieldGroup({required this.label, required this.addHint, this.firstHint}) {
    // Only Ingredients starts with an empty first row.
    if (firstHint != null) rows.add(TextEditingController());
  }

  final String label;
  final String addHint;
  final String? firstHint;

  final List<TextEditingController> rows = [];
  final TextEditingController addController = TextEditingController();
  final FocusNode addFocus = FocusNode();
  final FocusNode firstFocus = FocusNode();

  /// Moves whatever is typed in the add field into a new row above it.
  void commit() {
    final value = addController.text.trim();
    if (value.isEmpty) return;
    rows.add(TextEditingController(text: value));
    addController.clear();
  }

  /// All items in this group. Commas split a row into separate items.
  List<String> values() {
    final values = <String>[];
    for (final controller in [...rows, addController]) {
      for (final part in controller.text.split(',')) {
        final v = part.trim();
        if (v.isNotEmpty) values.add(v);
      }
    }
    return values;
  }

  void dispose() {
    for (final c in rows) {
      c.dispose();
    }
    addController.dispose();
    addFocus.dispose();
    firstFocus.dispose();
  }
}

/// Find Recipe screen. Embedded in AppScaffold, so it has no Scaffold or
/// AppBar of its own.
class InputPage extends StatefulWidget {
  const InputPage({
    super.key,
    this.onViewSaved,
  });

  final VoidCallback? onViewSaved;

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _ingredients = _FieldGroup(
    label: 'Ingredients',
    addHint: 'Add New Ingredient...',
    firstHint: '1st Ingredient',
  );
  final _exclude = _FieldGroup(
    label: 'Exclude Ingredients',
    addHint: 'Add Ingredient to Exclude...',
  );
  final _tools = _FieldGroup(label: 'Tools', addHint: 'Add New Tool...');

  String? _ingredientsError;
  String? _excludeError;

  List<_FieldGroup> get _groups => [_ingredients, _exclude, _tools];

  @override
  void dispose() {
    for (final g in _groups) {
      g.dispose();
    }
    super.dispose();
  }

  /// Enter / Done on an "Add New ..." field: turn it into a row and keep the
  /// cursor there so the user can keep typing the next one.
  void _onAdd(_FieldGroup group) {
    setState(group.commit);
    group.addFocus.requestFocus();
  }

  void _clearErrors() {
    if (_ingredientsError != null || _excludeError != null) {
      setState(() {
        _ingredientsError = null;
        _excludeError = null;
      });
    }
  }

  Future<void> _submit() async {
    // Anything still typed in an add field counts, like the web form.
    setState(() {
      for (final g in _groups) {
        g.commit();
      }
      _ingredientsError = null;
      _excludeError = null;
    });

    final ingredients = _ingredients.values();
    final exclude = _exclude.values();
    final tools = _tools.values();

    // Ingredients are required, the rest is optional.
    if (ingredients.isEmpty) {
      setState(() => _ingredientsError = 'Add at least one ingredient.');
      _ingredients.firstFocus.requestFocus();
      return;
    }

    // The same item can't be both included and excluded.
    final included = ingredients.map((v) => v.toLowerCase()).toSet();
    final clash = exclude
        .where((v) => included.contains(v.toLowerCase()))
        .toList();
    if (clash.isNotEmpty) {
      setState(() {
        _excludeError = '"${clash.first}" is also in your ingredients.';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    // Tapping outside the popup or the system back button counts as cancel.
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x8C000000), // rgba(0, 0, 0, 0.55)
      builder: (_) => _ConfirmDialog(
        ingredients: ingredients,
        exclude: exclude,
        tools: tools,
      ),
    );
    if (confirmed != true || !mounted) return;

    final query = RecipeSearchQuery(
      ingredients: ingredients,
      exclude: exclude,
      tools: tools,
    );

    // TODO(connect 4/8): the search starts here. The user confirmed the
    // popup and `query` holds the three lists. Replace this whole if/else
    // with a push to the results flow (see TODO 5/8 in results_page.dart):
    //
    //   Navigator.of(context).push(MaterialPageRoute(
    //     builder: (_) => ResultsLoader(query: query),
    //   ));
    //
    // Then delete the `onSearch` parameter and its doc comment above, since
    // nothing needs to be passed in any more. (Add the import for the loader.)
<<<<<<< HEAD
    final viewSaved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ResultsLoader(query: query),
      ),
    );

    if (viewSaved == true && mounted) {
      widget.onViewSaved?.call();
    }
=======
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ResultsLoader(query: query)));
>>>>>>> origin/dev
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildGroup(_ingredients, error: _ingredientsError),
                const SizedBox(height: 20),
                _buildGroup(_exclude, error: _excludeError),
                const SizedBox(height: 20),
                _buildGroup(_tools),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary1,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 29,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Find Recipe'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(_FieldGroup group, {String? error}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.label,
          style: const TextStyle(
            fontSize: 17.6,
            fontWeight: FontWeight.w700,
            color: _FinderColors.label,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < group.rows.length; i++) ...[
          _field(
            key: ObjectKey(group.rows[i]),
            controller: group.rows[i],
            focusNode: (i == 0 && group.firstHint != null)
                ? group.firstFocus
                : null,
            hint: (i == 0 && group.firstHint != null) ? group.firstHint : null,
            action: TextInputAction.next,
          ),
          const SizedBox(height: 12),
        ],
        _field(
          controller: group.addController,
          focusNode: group.addFocus,
          hint: group.addHint,
          action: TextInputAction.done,
          // Overriding onEditingComplete stops Flutter from closing the
          // keyboard, so the user can keep adding items.
          onEditingComplete: () => _onAdd(group),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary1,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _field({
    Key? key,
    required TextEditingController controller,
    required TextInputAction action,
    FocusNode? focusNode,
    String? hint,
    VoidCallback? onEditingComplete,
  }) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );

    return TextField(
      key: key,
      controller: controller,
      focusNode: focusNode,
      textInputAction: action,
      onEditingComplete: onEditingComplete,
      onChanged: (_) => _clearErrors(),
      autocorrect: false,
      style: const TextStyle(fontSize: 16, color: _FinderColors.inputText),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: _FinderColors.inputBg,
        hintText: hint,
        hintStyle: const TextStyle(color: _FinderColors.hint),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: border(_FinderColors.inputBorder, 1),
        enabledBorder: border(_FinderColors.inputBorder, 1),
        focusedBorder: border(AppColors.primary1, 2),
      ),
    );
  }
}

/// "Are you sure?" popup listing what is about to be searched. Pops `true`
/// on Confirm and `false` on Cancel.
class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.ingredients,
    required this.exclude,
    required this.tools,
  });

  final List<String> ingredients;
  final List<String> exclude;
  final List<String> tools;

  /// One numbered section. Empty sections are left out entirely.
  List<Widget> _section(String text, List<String> items) {
    if (items.isEmpty) return const [];
    return [
      Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
      const SizedBox(height: 20),
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 28, child: Text('${i + 1}.')),
              Expanded(child: Text(items[i])),
            ],
          ),
        ),
      const SizedBox(height: 28),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Matches the web's @media (max-width: 480px) layout.
    final narrow = MediaQuery.of(context).size.width <= 480;

    final confirm = ElevatedButton(
      onPressed: () => Navigator.of(context).pop(true),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary1,
        elevation: 0,
        side: const BorderSide(color: Colors.white, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: const Text('Confirm'),
    );

    final cancel = OutlinedButton(
      onPressed: () => Navigator.of(context).pop(false),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: const Text('Cancel'),
    );

    return Dialog(
      backgroundColor: AppColors.primary1,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512),
        child: SingleChildScrollView(
          padding: narrow
              ? const EdgeInsets.symmetric(horizontal: 20, vertical: 24)
              : const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Are you sure?',
                  style: TextStyle(
                    fontSize: narrow ? 24 : 32,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                ..._section(
                  'You are about to search for recipes containing:',
                  ingredients,
                ),
                ..._section('Without these ingredients:', exclude),
                ..._section('With these tools available:', tools),
                if (narrow)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [cancel, const SizedBox(height: 12), confirm],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [confirm, const SizedBox(width: 12), cancel],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

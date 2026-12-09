import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal_plan.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../services/meal_plan_api.dart';
import '../theme/app_colors.dart';
import 'meal_plan_recipe_selection_page.dart';

class MealPlanFormPage extends StatefulWidget {
  const MealPlanFormPage({super.key, this.plan});

  final MealPlan? plan;

  @override
  State<MealPlanFormPage> createState() => _MealPlanFormPageState();
}

class _MealPlanFormPageState extends State<MealPlanFormPage> {
  static const _inputColor = Color(0xFFFFF8C9);
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  bool _isSaving = false;

  bool get _isEditing => widget.plan != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.plan?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.plan?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    await _openRecipeSelection(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
    );
  }

  Future<void> _skipPlanDetails() async {
    final plan = widget.plan;
    if (_isSaving || plan == null) return;

    await _openRecipeSelection(
      title: plan.title,
      description: plan.description,
    );
  }

  Future<void> _openRecipeSelection({
    required String title,
    required String description,
  }) async {
    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return;

    setState(() => _isSaving = true);
    try {
      final plan = await Navigator.push<MealPlan>(
        context,
        MaterialPageRoute(
          builder: (_) => MealPlanRecipeSelectionPage(
            title: title,
            description: description,
            token: token,
            mealPlanApi: MealPlanApi(auth.apiClient),
            existingPlan: widget.plan,
            initialSelectedRecipeIds:
                widget.plan?.items.map((item) => item.recipe.id).toList() ??
                const [],
          ),
        ),
      );

      if (plan != null && mounted) {
        Navigator.pop(context, plan);
      } else if (mounted) {
        if (_isEditing) {
          Navigator.pop(context);
        } else {
          setState(() => _isSaving = false);
        }
      }
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException
          ? error.message
          : error is NetworkException
          ? error.message
          : 'Could not save this meal plan.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary2,
        foregroundColor: Colors.white,
        title: Text(_isEditing ? 'Edit Meal Plan' : 'Meal Plan'),
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Meal Plan',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: const Color(0xFF8A2C25),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Plan Title and Description',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Title',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 255,
                          decoration: _inputDecoration('Input New Title'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Description',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _descriptionController,
                          textCapitalization: TextCapitalization.sentences,
                          minLines: 4,
                          maxLines: 5,
                          decoration: _inputDecoration('Input New Description'),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: _isSaving
                                  ? null
                                  : () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary1,
                              ),
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 8),
                            if (_isEditing) ...[
                              TextButton(
                                onPressed: _isSaving ? null : _skipPlanDetails,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.primary1,
                                ),
                                child: const Text('Skip'),
                              ),
                              const SizedBox(width: 8),
                            ],
                            FilledButton(
                              onPressed: _isSaving ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary1,
                                foregroundColor: Colors.white,
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(_isEditing ? 'Next' : 'Add'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: _inputColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFD6C45C)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.primary1, width: 1.5),
      ),
    );
  }
}

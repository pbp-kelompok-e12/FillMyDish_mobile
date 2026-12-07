import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_plan.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../services/meal_plan_api.dart';
import '../theme/app_colors.dart';
import 'meal_plan_detail_page.dart';
import 'meal_plan_form_page.dart';

class MealPlanPage extends StatefulWidget {
  const MealPlanPage({super.key});

  @override
  State<MealPlanPage> createState() => _MealPlanPageState();
}

class _MealPlanPageState extends State<MealPlanPage> {
  static const _planCardColor = Color(0xFF4E5E58);
  static const _planHoverColor = Color(0xFF7B8F88);
  late final MealPlanApi _mealPlanApi;
  String? _token;
  List<MealPlan> _plans = [];
  final Set<int> _deletingPlanIds = {};
  bool _isLoading = true;
  String? _errorMessage;
  int? _hoveredPlanIndex;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthState>();
    _mealPlanApi = MealPlanApi(auth.apiClient);
    _token = auth.token;
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final token = _token;
    if (token == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Please log in to view your meal plans.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final plans = await _mealPlanApi.getMealPlans(token: token);
      if (!mounted) return;
      setState(() {
        _plans = plans;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _errorText(error);
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateForm() async {
    final plan = await Navigator.of(context).push<MealPlan>(
      MaterialPageRoute(builder: (_) => const MealPlanFormPage()),
    );

    if (plan == null || !mounted) return;
    setState(() => _plans.insert(0, plan));
  }

  Future<void> _confirmDelete(MealPlan plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary1,
        title: const Text(
          'Delete Plan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to delete this plan?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.primary1,
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed == true) await _deletePlan(plan);
  }

  Future<void> _deletePlan(MealPlan plan) async {
    final id = plan.id;
    final token = _token;
    if (id == null || token == null) return;

    setState(() => _deletingPlanIds.add(id));
    try {
      await _mealPlanApi.deleteMealPlan(id, token: token);
      if (!mounted) return;
      setState(() {
        _plans.removeWhere((item) => item.id == id);
        _deletingPlanIds.remove(id);
        _hoveredPlanIndex = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _deletingPlanIds.remove(id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorText(error))),
      );
    }
  }

  String _errorText(Object error) {
    if (error is ApiException) return 'Request failed: ${error.message}';
    if (error is NetworkException) return error.message;
    return 'Something went wrong. Please try again.';
  }

  void _openPlan(MealPlan plan) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealPlanDetailPage(
          plan: plan,
          onPlanUpdated: _updatePlan,
        ),
      ),
    );
  }

  void _updatePlan(MealPlan updatedPlan) {
    final index = _plans.indexWhere((plan) => plan.id == updatedPlan.id);
    if (index == -1) return;
    setState(() => _plans[index] = updatedPlan);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _openCreateForm,
              icon: const Icon(Icons.add),
              label: const Text('Make a New One'),
              style: TextButton.styleFrom(foregroundColor: Colors.black87),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? _buildErrorState()
                : _plans.isEmpty
                ? _buildEmptyState()
                : _buildPlanList(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_errorMessage!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          TextButton(onPressed: _loadPlans, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
        decoration: BoxDecoration(
          color: _planHoverColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          'No Meal Plan yet. Click "Make a New One" to create one.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
        ),
      ),
    );
  }

  Widget _buildPlanList() {
    return ListView.separated(
      itemCount: _plans.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final plan = _plans[index];
        return GestureDetector(
          onTap: () => _openPlan(plan),
          child: MouseRegion(
            onEnter: (_) => setState(() => _hoveredPlanIndex = index),
            onExit: (_) => setState(() => _hoveredPlanIndex = null),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _hoveredPlanIndex == index
                    ? _planHoverColor
                    : _planCardColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plan.description.isEmpty
                              ? 'Description'
                              : plan.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _deletingPlanIds.contains(plan.id)
                        ? null
                        : () => _confirmDelete(plan),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary1,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(72, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: _deletingPlanIds.contains(plan.id)
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Delete'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

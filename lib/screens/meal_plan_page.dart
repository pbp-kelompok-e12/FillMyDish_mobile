import 'package:flutter/material.dart';

import '../models/meal_plan.dart';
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
  final List<MealPlan> _plans = [];
  int? _hoveredPlanIndex;

  Future<void> _openCreateForm() async {
    final plan = await Navigator.of(context).push<MealPlan>(
      MaterialPageRoute(builder: (_) => const MealPlanFormPage()),
    );

    if (plan == null || !mounted) return;
    setState(() => _plans.insert(0, plan));
  }

  void _openPlan(MealPlan plan) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MealPlanDetailPage(plan: plan)),
    );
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
            child: _plans.isEmpty ? _buildEmptyState() : _buildPlanList(),
          ),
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
                    onPressed: () => setState(() {
                      _plans.removeAt(index);
                      _hoveredPlanIndex = null;
                    }),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary1,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(72, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Delete'),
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

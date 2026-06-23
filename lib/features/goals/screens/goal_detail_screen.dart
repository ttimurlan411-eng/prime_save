import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/goal_model.dart';
import '../providers/goal_provider.dart';

class GoalDetailScreen extends ConsumerWidget {
  final String goalId;

  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsState = ref.watch(goalsProvider);
    final goal = goalsState.goals.where((g) => g.id == goalId).firstOrNull;

    if (goalsState.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Goal Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (goal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Goal Details')),
        body: Center(
          child: Text(
            'Goal not found',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Goal Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/goals/$goalId/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outlined),
            onPressed: () => _confirmDelete(context, ref, goal),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            _buildHeader(context, goal),
            const SizedBox(height: 16),
            _buildProgressSection(context, goal),
            const SizedBox(height: 16),
            _buildDetailsSection(context, goal),
            const SizedBox(height: 16),
            if (goal.description.isNotEmpty)
              _buildDescriptionSection(context, goal),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, GoalModel goal) {
    final progressColor = _getProgressColor(goal.progress);

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: progressColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              goal.isCompleted
                  ? Icons.emoji_events_rounded
                  : Icons.flag_rounded,
              size: 28,
              color: progressColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  goal.isCompleted
                      ? 'Goal achieved!'
                      : goal.isOverdue
                          ? 'Past deadline'
                          : '${goal.daysRemaining} days remaining',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: goal.isOverdue
                            ? AppColors.expenseRed
                            : AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context, GoalModel goal) {
    final progress = goal.progress.clamp(0.0, 1.0);
    final percentage = goal.progressPercentage.toStringAsFixed(1);
    final progressColor = _getProgressColor(goal.progress);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                '$percentage%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: progressColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStat(
                  context,
                  label: 'Current',
                  value: '${AppConstants.currencySymbol}${goal.currentAmount.toStringAsFixed(0)}',
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStat(
                  context,
                  label: 'Target',
                  value: '${AppConstants.currencySymbol}${goal.targetAmount.toStringAsFixed(0)}',
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStat(
                  context,
                  label: 'Remaining',
                  value: '${AppConstants.currencySymbol}${goal.remainingAmount.toStringAsFixed(0)}',
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, GoalModel goal) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Details',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            context,
            icon: Icons.calendar_today_outlined,
            label: 'Deadline',
            value: _formatDate(goal.deadline),
            color: goal.isOverdue ? AppColors.expenseRed : null,
          ),
          const Divider(height: 24),
          _buildInfoRow(
            context,
            icon: Icons.timer_outlined,
            label: 'Time Remaining',
            value: goal.isCompleted
                ? 'Completed'
                : '${goal.daysRemaining} day${goal.daysRemaining == 1 ? '' : 's'}',
            color: goal.isOverdue ? AppColors.expenseRed : AppColors.info,
          ),
          const Divider(height: 24),
          _buildInfoRow(
            context,
            icon: Icons.check_circle_outline,
            label: 'Status',
            value: goal.isCompleted
                ? 'Completed'
                : goal.isOverdue
                    ? 'Overdue'
                    : 'In Progress',
            color: goal.isCompleted
                ? AppColors.success
                : goal.isOverdue
                    ? AppColors.expenseRed
                    : AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(BuildContext context, GoalModel goal) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            goal.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    final displayColor = color ?? AppColors.onSurface;
    return Row(
      children: [
        Icon(icon, size: 20, color: displayColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: displayColor,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 1.0) return AppColors.success;
    if (progress >= 0.5) return AppColors.primary;
    return AppColors.warning;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    GoalModel goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Goal'),
        content: Text(
          'Are you sure you want to delete "${goal.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.expenseRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await ref.read(goalsProvider.notifier).deleteGoal(goal.id);
      if (success && context.mounted) {
        context.pop();
      }
    }
  }
}

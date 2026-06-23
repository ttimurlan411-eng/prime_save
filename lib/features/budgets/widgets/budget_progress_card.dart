import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/budget_model.dart';

class BudgetProgressCard extends StatelessWidget {
  final BudgetModel budget;
  final double spentAmount;

  const BudgetProgressCard({
    super.key,
    required this.budget,
    required this.spentAmount,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = budget.usagePercentage.clamp(0.0, 100.0);
    final progress = (percentage / 100.0).clamp(0.0, 1.0);
    final progressColor = _getProgressColor(percentage);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                budget.monthLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: progressColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
                child: _buildAmountColumn(
                  context,
                  label: 'Budget',
                  amount: budget.totalBudget,
                  color: AppColors.onSurface,
                ),
              ),
              Expanded(
                child: _buildAmountColumn(
                  context,
                  label: 'Spent',
                  amount: spentAmount,
                  color: progressColor,
                ),
              ),
              Expanded(
                child: _buildAmountColumn(
                  context,
                  label: 'Remaining',
                  amount: budget.remainingAmount,
                  color: budget.isOverBudget
                      ? AppColors.expenseRed
                      : AppColors.success,
                ),
              ),
            ],
          ),
          if (budget.isOverBudget) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.expenseRed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 18,
                    color: AppColors.expenseRed,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Over budget by ${AppConstants.currencySymbol}${budget.overBudgetAmount.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.expenseRed,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAmountColumn(
    BuildContext context, {
    required String label,
    required double amount,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          '${AppConstants.currencySymbol}${amount.toStringAsFixed(0)}',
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
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 100) return AppColors.expenseRed;
    if (percentage >= 80) return AppColors.warning;
    return AppColors.primary;
  }
}

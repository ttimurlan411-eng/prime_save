import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/budget_model.dart';

class BudgetInsightCard extends StatelessWidget {
  final double usagePercentage;
  final BudgetStatus status;

  const BudgetInsightCard({
    super.key,
    required this.usagePercentage,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon, String label, String description) =
        _getInsightData();

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${usagePercentage.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  (Color, IconData, String, String) _getInsightData() {
    switch (status) {
      case BudgetStatus.safe:
        return (
          AppColors.success,
          Icons.check_circle_rounded,
          'Safe',
          'Your spending is well within budget.',
        );
      case BudgetStatus.warning:
        return (
          AppColors.warning,
          Icons.warning_amber_rounded,
          'Warning',
          'You\'ve used 80% or more of your budget.',
        );
      case BudgetStatus.critical:
        return (
          AppColors.expenseRed,
          Icons.error_rounded,
          'Critical',
          'You\'ve exceeded your budget limit.',
        );
    }
  }
}

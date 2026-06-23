import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/analytics_models.dart';

class InsightCard extends StatelessWidget {
  final FinancialInsight insight;

  const InsightCard({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (insight.type) {
      InsightType.positive => (AppColors.success, Icons.check_circle_rounded),
      InsightType.warning => (AppColors.warning, Icons.warning_amber_rounded),
      InsightType.critical => (AppColors.expenseRed, Icons.error_rounded),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              insight.message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurface,
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

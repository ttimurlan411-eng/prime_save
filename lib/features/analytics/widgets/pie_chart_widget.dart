import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/analytics_models.dart';

class CategoryPieChart extends StatelessWidget {
  final List<CategorySpending> categories;

  const CategoryPieChart({super.key, required this.categories});

  static const _chartColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.tertiary,
    AppColors.warning,
    AppColors.expenseRed,
    AppColors.info,
  ];

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return Center(
        child: Text(
          'No expense data',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sections: _buildSections(),
              centerSpaceRadius: 50,
              sectionsSpace: 2,
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(categories.length, (i) {
          final cat = categories[i];
          final color = _chartColors[i % _chartColors.length];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cat.category,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurface,
                        ),
                  ),
                ),
                Text(
                  '${cat.percentage.toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(width: 16),
                Text(
                  '\$${cat.amount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  List<PieChartSectionData> _buildSections() {
    return List.generate(categories.length, (i) {
      final cat = categories[i];
      final color = _chartColors[i % _chartColors.length];
      final isSmall = cat.percentage < 5;

      return PieChartSectionData(
        color: color,
        value: cat.percentage,
        title: isSmall ? '' : '${cat.percentage.toStringAsFixed(0)}%',
        radius: isSmall ? 25 : 30,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        badgeWidget: isSmall
            ? Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  cat.percentage.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 8, color: Colors.white),
                ),
              )
            : null,
        badgePositionPercentageOffset: 1.3,
      );
    });
  }
}

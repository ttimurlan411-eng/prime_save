import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/analytics_provider.dart';
import '../widgets/pie_chart_widget.dart';

class CategoryAnalyticsScreen extends ConsumerWidget {
  const CategoryAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final categories = state.data.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : categories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.pie_chart_outline_rounded,
                          size: 80,
                          color: AppColors.onSurfaceVariant
                              .withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      Text('No categories yet',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.onSurface)),
                      const SizedBox(height: 8),
                      Text('Add expenses to see category breakdown',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.outline.withValues(alpha: 0.15),
                          ),
                        ),
                        child: CategoryPieChart(categories: categories),
                      ),
                      const SizedBox(height: 24),
                      Text('All Categories',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      ...categories.map((cat) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildCategoryRow(context, cat),
                          )),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCategoryRow(
    BuildContext context,
    dynamic cat,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cat.category,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w500,
                        )),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (cat.percentage / 100).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getCategoryColor(cat.category),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 80,
            child: Text('${cat.percentage.toStringAsFixed(1)}%',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    )),
          ),
          SizedBox(
            width: 80,
            child: Text(
                '${AppConstants.currencySymbol}${cat.amount.toStringAsFixed(0)}',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    )),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    const colors = {
      'Food': AppColors.primary,
      'Transport': AppColors.secondary,
      'Shopping': AppColors.tertiary,
      'Bills': AppColors.warning,
      'Entertainment': AppColors.expenseRed,
    };
    return colors[category] ?? AppColors.info;
  }
}

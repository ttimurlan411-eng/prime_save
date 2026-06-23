import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/analytics_provider.dart';

class BudgetAnalyticsScreen extends ConsumerWidget {
  const BudgetAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final budget = state.data.budget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Analytics'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : budget == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.account_balance_outlined,
                          size: 80,
                          color: AppColors.onSurfaceVariant
                              .withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      Text('No budget set',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.onSurface)),
                      const SizedBox(height: 8),
                      Text('Create a budget to see analytics',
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
                    children: [
                      _buildCircularProgress(context, budget),
                      const SizedBox(height: 24),
                      _buildStatsGrid(context, budget),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCircularProgress(BuildContext context, dynamic budget) {
    final percentage = budget.usagePercentage.clamp(0.0, 100.0);
    final color = _getColor(percentage);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        color: color,
                        value: percentage,
                        radius: 50,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        color: AppColors.surfaceVariant,
                        value: 100.0 - percentage,
                        radius: 50,
                        showTitle: false,
                      ),
                    ],
                    sectionsSpace: 0,
                    centerSpaceRadius: 60,
                    borderData: FlBorderData(show: false),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      'Used',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Budget Usage',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, dynamic budget) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Budget Breakdown',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  )),
          const SizedBox(height: 16),
          _buildStatRow(context, 'Budget Amount',
              '${AppConstants.currencySymbol}${budget.budgetAmount.toStringAsFixed(0)}'),
          const Divider(height: 24),
          _buildStatRow(
              context,
              'Spent Amount',
              '${AppConstants.currencySymbol}${budget.spentAmount.toStringAsFixed(0)}',
              color: AppColors.expenseRed),
          const Divider(height: 24),
          _buildStatRow(
              context,
              'Remaining',
              '${AppConstants.currencySymbol}${budget.remainingAmount.toStringAsFixed(0)}',
              color: budget.isOverBudget
                  ? AppColors.expenseRed
                  : AppColors.success),
          const Divider(height: 24),
          _buildStatRow(
              context,
              'Usage',
              '${budget.usagePercentage.toStringAsFixed(1)}%',
              color: _getColor(budget.usagePercentage)),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    final displayColor = color ?? AppColors.onSurface;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                )),
        Text(value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: displayColor,
                  fontWeight: FontWeight.w600,
                )),
      ],
    );
  }

  Color _getColor(double percentage) {
    if (percentage >= 100) return AppColors.expenseRed;
    if (percentage >= 80) return AppColors.warning;
    return AppColors.primary;
  }
}

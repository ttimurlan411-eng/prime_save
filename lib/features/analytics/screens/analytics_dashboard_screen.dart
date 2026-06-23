import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../models/analytics_models.dart';
import '../providers/analytics_provider.dart';
import '../widgets/analytics_card.dart';
import '../widgets/insight_card.dart';
import '../widgets/pie_chart_widget.dart';
import '../widgets/line_chart_widget.dart';

class AnalyticsDashboardScreen extends ConsumerWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final data = state.data;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: _buildBody(context, ref, state, data),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AnalyticsState state,
    AnalyticsData data,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 64, color: AppColors.expenseRed),
              const SizedBox(height: 16),
              Text('Something went wrong',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.onSurface,
                      )),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => ref.invalidate(analyticsProvider),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryGrid(context, data),
          const SizedBox(height: 24),
          if (data.insights.isNotEmpty) ...[
            SectionHeader(title: 'Insights'),
            const SizedBox(height: 12),
            ...data.insights.map(
              (insight) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InsightCard(insight: insight),
              ),
            ),
            const SizedBox(height: 24),
          ],
          SectionHeader(
            title: 'Spending by Category',
            actionLabel: 'Details',
            onActionTap: () => context.push('/analytics/categories'),
          ),
          const SizedBox(height: 12),
          CategoryPieChart(categories: data.categories),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Monthly Trend',
            actionLabel: 'View All',
            onActionTap: () => context.push('/analytics/trends'),
          ),
          const SizedBox(height: 12),
          SpendingLineChart(
            monthlyTrend: data.monthlyTrend,
            isDaily: false,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildCompactCard(
                  context,
                  title: 'Budget',
                  value: data.budget != null
                      ? '${data.budget!.usagePercentage.toStringAsFixed(0)}%'
                      : 'N/A',
                  subtitle: data.budget != null
                      ? '\$${data.budget!.spentAmount.toStringAsFixed(0)} / \$${data.budget!.budgetAmount.toStringAsFixed(0)}'
                      : 'No budget set',
                  color: data.budget != null
                      ? _getBudgetColor(data.budget!.usagePercentage)
                      : AppColors.onSurfaceVariant,
                  onTap: () => context.push('/analytics/budget'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactCard(
                  context,
                  title: 'Goals',
                  value: data.goals.totalGoals > 0
                      ? '${data.goals.completionPercentage.toStringAsFixed(0)}%'
                      : 'No goals',
                  subtitle: data.goals.totalGoals > 0
                      ? '${data.goals.completedGoals}/${data.goals.totalGoals} done'
                      : null,
                  color: AppColors.tertiary,
                  onTap: () => context.push('/analytics/goals'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid(BuildContext context, AnalyticsData data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AnalyticsCard(
                title: 'Total Expenses',
                value: '\$${data.totalExpenses.toStringAsFixed(0)}',
                icon: Icons.receipt_long_rounded,
                color: AppColors.expenseRed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnalyticsCard(
                title: 'Monthly Spending',
                value: '\$${data.monthlySpending.toStringAsFixed(0)}',
                icon: Icons.trending_up_rounded,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AnalyticsCard(
                title: 'Savings Rate',
                value: '${data.savingsRate.toStringAsFixed(0)}%',
                icon: Icons.savings_rounded,
                color: AppColors.success,
                subtitle: data.budget != null
                    ? '\$${data.budget!.remainingAmount.toStringAsFixed(0)} saved'
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnalyticsCard(
                title: 'Active Goals',
                value: '${data.goals.activeGoals}',
                icon: Icons.flag_rounded,
                color: AppColors.tertiary,
                subtitle: data.goals.totalGoals > 0
                    ? '${data.goals.completedGoals} completed'
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactCard(
    BuildContext context, {
    required String title,
    required String value,
    String? subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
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
              Text(value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      )),
              const SizedBox(height: 4),
              Text(title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      )),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 11,
                        )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getBudgetColor(double percentage) {
    if (percentage >= 100) return AppColors.expenseRed;
    if (percentage >= 80) return AppColors.warning;
    return AppColors.primary;
  }
}

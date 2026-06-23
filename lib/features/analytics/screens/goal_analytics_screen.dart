import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/analytics_provider.dart';

class GoalAnalyticsScreen extends ConsumerWidget {
  const GoalAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final goals = state.data.goals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Goal Analytics'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : goals.totalGoals == 0
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.flag_outlined,
                          size: 80,
                          color: AppColors.onSurfaceVariant
                              .withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      Text('No goals yet',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.onSurface)),
                      const SizedBox(height: 8),
                      Text('Create savings goals to see analytics',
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
                      _buildProgressChart(context, goals),
                      const SizedBox(height: 24),
                      _buildStatsGrid(context, goals),
                    ],
                  ),
                ),
    );
  }

  Widget _buildProgressChart(BuildContext context, dynamic goals) {
    final completion = goals.completionPercentage.clamp(0.0, 100.0);
    final color = _getColor(completion);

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
                        value: completion,
                        radius: 50,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        color: AppColors.surfaceVariant,
                        value: 100.0 - completion,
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
                      '${completion.toStringAsFixed(1)}%',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      'Complete',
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
            'Overall Goal Progress',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, dynamic goals) {
    final completionColor = _getColor(goals.completionPercentage);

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
          Text('Goals Overview',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  )),
          const SizedBox(height: 16),
          _buildStatRow(context, 'Total Goals', '${goals.totalGoals}'),
          const Divider(height: 24),
          _buildStatRow(context, 'Active Goals', '${goals.activeGoals}',
              color: AppColors.warning),
          const Divider(height: 24),
          _buildStatRow(context, 'Completed Goals', '${goals.completedGoals}',
              color: AppColors.success),
          const Divider(height: 24),
          _buildStatRow(
              context,
              'Total Target',
              '${AppConstants.currencySymbol}${goals.totalTarget.toStringAsFixed(0)}'),
          const Divider(height: 24),
          _buildStatRow(
              context,
              'Total Saved',
              '${AppConstants.currencySymbol}${goals.totalSaved.toStringAsFixed(0)}',
              color: AppColors.primary),
          const Divider(height: 24),
          _buildStatRow(
              context,
              'Completion',
              '${goals.completionPercentage.toStringAsFixed(1)}%',
              color: completionColor),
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
    if (percentage >= 100) return AppColors.success;
    if (percentage >= 50) return AppColors.primary;
    return AppColors.warning;
  }
}

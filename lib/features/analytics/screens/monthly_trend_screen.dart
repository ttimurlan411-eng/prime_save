import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/analytics_provider.dart';
import '../widgets/line_chart_widget.dart';

class MonthlyTrendScreen extends ConsumerStatefulWidget {
  const MonthlyTrendScreen({super.key});

  @override
  ConsumerState<MonthlyTrendScreen> createState() =>
      _MonthlyTrendScreenState();
}

class _MonthlyTrendScreenState extends ConsumerState<MonthlyTrendScreen> {
  int _selectedView = 1; // 0=weekly, 1=monthly

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(analyticsProvider);
    final data = state.data;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending Trends'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildToggle(),
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.all(AppConstants.defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_selectedView == 0) ...[
                          Text('Daily Spending (This Month)',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                      color: AppColors.onSurface,
                                      fontWeight: FontWeight.w600)),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.outline
                                    .withValues(alpha: 0.15),
                              ),
                            ),
                            child: SpendingLineChart(
                              dailySpending: data.dailySpending,
                              isDaily: true,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildDailyList(data.dailySpending),
                        ] else ...[
                          Text('Monthly Trend',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                      color: AppColors.onSurface,
                                      fontWeight: FontWeight.w600)),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.outline
                                    .withValues(alpha: 0.15),
                              ),
                            ),
                            child: SpendingLineChart(
                              monthlyTrend: data.monthlyTrend,
                              isDaily: false,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildMonthlyList(data.monthlyTrend),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildToggle() {
    return Container(
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildToggleButton('Daily', 0),
          ),
          Expanded(
            child: _buildToggleButton('Monthly', 1),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String label, int index) {
    final isSelected = _selectedView == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedView = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDailyList(List<dynamic> dailySpending) {
    if (dailySpending.isEmpty) {
      return Center(
        child: Text('No daily data',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.onSurfaceVariant)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Daily Breakdown',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                )),
        const SizedBox(height: 12),
        ...dailySpending.map((day) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.outline.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'Day ${day.date.day}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.onSurface),
                    ),
                    const Spacer(),
                    Text(
                      '${AppConstants.currencySymbol}${day.amount.toStringAsFixed(0)}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                              color: AppColors.expenseRed,
                              fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildMonthlyList(List<dynamic> monthlyTrend) {
    if (monthlyTrend.isEmpty) {
      return Center(
        child: Text('No monthly data',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.onSurfaceVariant)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Monthly Breakdown',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                )),
        const SizedBox(height: 12),
        ...monthlyTrend.map((trend) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.outline.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    Text(trend.label,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.onSurface)),
                    const Spacer(),
                    Text(
                        '${AppConstants.currencySymbol}${trend.amount.toStringAsFixed(0)}',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                                color: AppColors.expenseRed,
                                fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

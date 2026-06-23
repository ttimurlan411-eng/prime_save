import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/analytics_models.dart';

class SpendingLineChart extends StatelessWidget {
  final List<DailySpending> dailySpending;
  final List<MonthlyTrend> monthlyTrend;
  final bool isDaily;

  const SpendingLineChart({
    super.key,
    this.dailySpending = const [],
    this.monthlyTrend = const [],
    this.isDaily = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasData = isDaily ? dailySpending.isNotEmpty : monthlyTrend.isNotEmpty;

    if (!hasData) {
      return Center(
        child: Text(
          'No spending data',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      );
    }

    final spots = _buildSpots();
    if (spots.isEmpty) {
      return Center(
        child: Text(
          'No spending data',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      );
    }

    final maxY = spots
            .map((s) => s.y)
            .reduce((a, b) => a > b ? a : b) *
        1.2;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY > 0 ? maxY / 4 : 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.outline.withValues(alpha: 0.1),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == meta.min || value == meta.max) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      '\$${value.toInt()}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: isDaily ? (spots.length > 7 ? (spots.length / 5).ceilToDouble() : 1) : 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= spots.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      spots[index].label,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots.map((s) => FlSpot(s.x, s.y)).toList(),
              isCurved: true,
              color: AppColors.primary,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: spots.length <= 31,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 3,
                    color: AppColors.primary,
                    strokeWidth: 0,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_LineSpot> _buildSpots() {
    if (isDaily && dailySpending.isNotEmpty) {
      return List.generate(dailySpending.length, (i) {
        return _LineSpot(
          x: i.toDouble(),
          y: dailySpending[i].amount,
          label: '${dailySpending[i].date.day}',
        );
      });
    }

    if (!isDaily && monthlyTrend.isNotEmpty) {
      return List.generate(monthlyTrend.length, (i) {
        return _LineSpot(
          x: i.toDouble(),
          y: monthlyTrend[i].amount,
          label: monthlyTrend[i].label,
        );
      });
    }

    return [];
  }
}

class _LineSpot {
  final double x;
  final double y;
  final String label;
  const _LineSpot({
    required this.x,
    required this.y,
    required this.label,
  });
}

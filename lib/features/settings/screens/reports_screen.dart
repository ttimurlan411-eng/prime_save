import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/file_export_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../budgets/providers/budget_provider.dart';
import '../../goals/providers/goal_provider.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _isExporting = false;
  String? _lastExportPath;

  final _service = FileExportService();

  Future<void> _export(ExportFormat format) async {
    setState(() => _isExporting = true);
    try {
      final budgets = ref.read(budgetProvider);
      final goals = ref.read(goalsProvider);

      final budgetMaps = budgets.budgets
          .map((b) => {
                'label': '${b.monthLabel} ${b.year}',
                'totalBudget': b.totalBudget,
                'spentAmount': b.spentAmount,
                'remaining': b.remainingAmount,
                'usage': b.usagePercentage.toStringAsFixed(1),
              })
          .toList();

      final goalMaps = goals.goals
          .map((g) => {
                'title': g.title,
                'targetAmount': g.targetAmount,
                'currentAmount': g.currentAmount,
                'progress': '${g.progressPercentage.toStringAsFixed(0)}%',
                'deadline':
                    '${g.deadline.day}/${g.deadline.month}/${g.deadline.year}',
              })
          .toList();

      final now = DateTime.now();
      String path;
      if (format == ExportFormat.pdf) {
        path = await _service.generateMonthlyReportPdf(
          expenses: [],
          budgets: budgetMaps,
          goals: goalMaps,
          month: now.month,
          year: now.year,
        );
      } else {
        path = await _service.exportBudgets(
            budgets: budgetMaps, format: format);
      }

      setState(() => _lastExportPath = path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report exported as $format'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => _service.shareFile(path),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: AppColors.expenseRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(budgetProvider);
    final goals = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Export')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          _SectionCard(
            icon: Icons.assessment_outlined,
            title: 'Monthly Financial Report',
            subtitle: 'Complete PDF report with budgets, expenses, and goals',
            onTap: budgets.budgets.isEmpty && goals.goals.isEmpty
                ? null
                : () => _export(ExportFormat.pdf),
            disabled: budgets.budgets.isEmpty && goals.goals.isEmpty,
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.table_chart_outlined,
            title: 'Export as CSV',
            subtitle: 'Open in spreadsheet applications',
            onTap: budgets.budgets.isEmpty && goals.goals.isEmpty
                ? null
                : () => _export(ExportFormat.csv),
            disabled: budgets.budgets.isEmpty && goals.goals.isEmpty,
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.grid_on_outlined,
            title: 'Export as Excel (XLSX)',
            subtitle: 'Compatible with Microsoft Excel',
            onTap: budgets.budgets.isEmpty && goals.goals.isEmpty
                ? null
                : () => _export(ExportFormat.xlsx),
            disabled: budgets.budgets.isEmpty && goals.goals.isEmpty,
          ),
          if (_isExporting) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 8),
            const Center(
              child: Text('Generating report...',
                  style: TextStyle(color: AppColors.onSurfaceVariant)),
            ),
          ],
          if (_lastExportPath != null) ...[
            const SizedBox(height: 24),
            Center(
              child: FilledButton.icon(
                onPressed: () => _service.shareFile(_lastExportPath!),
                icon: const Icon(Icons.share_outlined),
                label: const Text('Share Report'),
              ),
            ),
          ],
          if (budgets.budgets.isEmpty && goals.goals.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: EmptyStateWidget(
                icon: Icons.bar_chart_outlined,
                title: 'No data to export',
                subtitle: 'Add budgets and goals first',
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool disabled;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: disabled
          ? AppColors.cardBackground.withValues(alpha: 0.5)
          : AppColors.cardBackground,
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child:
              Icon(icon, color: disabled ? AppColors.onSurfaceVariant : AppColors.primary, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: disabled ? AppColors.onSurfaceVariant : AppColors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13),
        ),
        trailing: onTap != null
            ? const Icon(Icons.download_outlined, color: AppColors.primary)
            : null,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}

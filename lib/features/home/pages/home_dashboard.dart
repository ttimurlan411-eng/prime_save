import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../widgets/expense_summary_card.dart';
import '../widgets/goals_summary_card.dart';
import '../widgets/monthly_budget_card.dart';
import '../widgets/total_balance_card.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.savings_outlined,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Prime Save'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TotalBalanceCard(),
            const SizedBox(height: 16),
            const MonthlyBudgetCard(),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Recent Expenses', actionLabel: 'See All'),
            const SizedBox(height: 12),
            const ExpenseSummaryCard(),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Savings Goals', actionLabel: 'See All'),
            const SizedBox(height: 12),
            const GoalsSummaryCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

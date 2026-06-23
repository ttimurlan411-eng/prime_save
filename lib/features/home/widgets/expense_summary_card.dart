import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class ExpenseSummaryCard extends StatelessWidget {
  const ExpenseSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.expenseRed,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Recent Expenses',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildExpenseItem(
            context,
            icon: Icons.shopping_cart_outlined,
            title: 'Groceries',
            amount: 85.50,
            date: 'Today',
          ),
          const Divider(height: 20),
          _buildExpenseItem(
            context,
            icon: Icons.electric_bolt_outlined,
            title: 'Utilities',
            amount: 120.00,
            date: 'Yesterday',
          ),
          const Divider(height: 20),
          _buildExpenseItem(
            context,
            icon: Icons.restaurant_outlined,
            title: 'Dining Out',
            amount: 45.00,
            date: 'Yesterday',
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required double amount,
    required String date,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              Text(
                date,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        Text(
          '-${AppConstants.currencySymbol}${amount.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.expenseRed,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

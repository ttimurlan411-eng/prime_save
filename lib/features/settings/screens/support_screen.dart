import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          _SupportCard(
            icon: Icons.help_outline,
            title: 'FAQ',
            description: 'Find answers to common questions',
            onTap: () {},
          ),
          _SupportCard(
            icon: Icons.forum_outlined,
            title: 'Contact Us',
            description: 'Get in touch with our support team',
            onTap: () {},
          ),
          _SupportCard(
            icon: Icons.feedback_outlined,
            title: 'Send Feedback',
            description: 'Help us improve Prime Save',
            onTap: () {},
          ),
          _SupportCard(
            icon: Icons.report_problem_outlined,
            title: 'Report a Bug',
            description: 'Let us know about any issues',
            onTap: () {},
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'We typically respond within 24 hours',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _SupportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(color: AppColors.onSurfaceVariant),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.onSurfaceVariant,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}

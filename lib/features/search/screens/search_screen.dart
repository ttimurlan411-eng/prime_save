import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search goals, notifications...',
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: (v) =>
              ref.read(searchQueryProvider.notifier).state = v,
        ),
      ),
      body: resultsAsync.when(
        loading: () => const ShimmerList(),
        error: (_, _) => const EmptyStateWidget(
          icon: Icons.error_outline,
          title: 'Search failed',
        ),
        data: (results) {
          final query = ref.watch(searchQueryProvider).trim();
          if (query.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.search_outlined,
              title: 'Search across goals, expenses, and notifications',
              subtitle: 'Type to start searching',
            );
          }
          if (results.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.search_off_outlined,
              title: 'No results found',
              subtitle: 'Try a different search term',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: results.length,
            itemBuilder: (_, i) {
              final r = results[i];
              final icon = _typeIcon(r.type);
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                title: Text(r.title,
                    style: const TextStyle(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w500)),
                subtitle: Text(r.subtitle,
                    style: const TextStyle(
                        color: AppColors.onSurfaceVariant, fontSize: 13)),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.onSurfaceVariant),
                onTap: () => _onResultTap(context, r),
              );
            },
          );
        },
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'Goal':
        return Icons.flag_outlined;
      case 'Expense':
        return Icons.receipt_long_outlined;
      case 'Notification':
        return Icons.notifications_outlined;
      default:
        return Icons.article_outlined;
    }
  }

  void _onResultTap(BuildContext context, SearchResult result) {
    if (result.routePath != null && result.routeArg != null) {
      final path = result.routePath!.replaceFirst(':goalId', result.routeArg!);
      context.push(path);
    }
  }
}

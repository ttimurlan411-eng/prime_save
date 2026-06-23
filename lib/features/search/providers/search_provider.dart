import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';

class SearchResult {
  final String id;
  final String type;
  final String title;
  final String subtitle;
  final String? routePath;
  final String? routeArg;

  const SearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.routePath,
    this.routeArg,
  });
}

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider.autoDispose<List<SearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  if (query.isEmpty) return [];

  final userId = ref.watch(authProvider).user?.uid ?? '';
  if (userId.isEmpty) return [];

  final firestore = FirebaseFirestore.instance;
  final results = <SearchResult>[];

  try {
    final goalSnap = await firestore
        .collection('goals')
        .where('userId', isEqualTo: userId)
        .get();

    for (final doc in goalSnap.docs) {
      final data = doc.data();
      final title = (data['title'] as String? ?? '');
      if (title.toLowerCase().contains(query)) {
        results.add(SearchResult(
          id: doc.id,
          type: 'Goal',
          title: title,
          subtitle: '\$${(data['targetAmount'] ?? 0)} target',
          routePath: '/goals/:goalId',
          routeArg: doc.id,
        ));
      }
    }
  } catch (_) {}

  try {
    final notifSnap = await firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();

    for (final doc in notifSnap.docs) {
      final data = doc.data();
      final title = data['title'] as String? ?? '';
      final message = data['message'] as String? ?? '';
      if (title.toLowerCase().contains(query) ||
          message.toLowerCase().contains(query)) {
        results.add(SearchResult(
          id: doc.id,
          type: 'Notification',
          title: title,
          subtitle: message,
        ));
      }
    }
  } catch (_) {}

  return results;
});

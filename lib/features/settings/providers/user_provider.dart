import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile_model.dart';
import '../repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final userProfileProvider = StreamProvider.family
    .autoDispose<UserProfileModel?, String>((ref, uid) {
  final repo = ref.watch(userRepositoryProvider);
  return repo.watchUser(uid);
});

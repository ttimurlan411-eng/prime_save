import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<UserProfileModel> _userRef(String uid) =>
      _firestore.collection('users').doc(uid).withConverter(
            fromFirestore: (snap, _) =>
                UserProfileModel.fromMap(snap.data()!),
            toFirestore: (user, _) => user.toMap(),
          );

  Future<UserProfileModel?> getUser(String uid) async {
    final snap = await _userRef(uid).get();
    return snap.data();
  }

  Stream<UserProfileModel?> watchUser(String uid) =>
      _userRef(uid).snapshots().map((snap) => snap.data());

  Future<void> setUser(UserProfileModel user) =>
      _userRef(user.uid).set(user);

  Future<void> updateUser({
    required String uid,
    String? displayName,
    String? photoURL,
    bool? notificationsEnabled,
  }) async {
    final data = <String, dynamic>{
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (displayName != null) data['displayName'] = displayName;
    if (photoURL != null) data['photoURL'] = photoURL;
    if (notificationsEnabled != null) {
      data['notificationsEnabled'] = notificationsEnabled;
    }
    await _userRef(uid).update(data);
  }
}

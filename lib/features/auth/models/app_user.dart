import 'package:firebase_auth/firebase_auth.dart';

class AppUser {
  final String uid;
  final String? email;
  final String? displayName;

  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
  });

  factory AppUser.fromFirebase(User user) {
    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  factory AppUser.empty() => const AppUser(uid: '');

  bool get isEmpty => uid.isEmpty;

  bool get isNotEmpty => uid.isNotEmpty;

  @override
  String toString() => 'AppUser(uid: $uid, email: $email)';
}

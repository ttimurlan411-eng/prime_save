class UserProfileModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoURL;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool notificationsEnabled;

  const UserProfileModel({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.photoURL,
    required this.createdAt,
    required this.updatedAt,
    this.notificationsEnabled = true,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoURL': photoURL,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'notificationsEnabled': notificationsEnabled,
      };

  factory UserProfileModel.fromMap(Map<String, dynamic> map) =>
      UserProfileModel(
        uid: map['uid'] as String? ?? '',
        email: map['email'] as String? ?? '',
        displayName: map['displayName'] as String? ?? '',
        photoURL: map['photoURL'] as String?,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : DateTime.now(),
        updatedAt: map['updatedAt'] != null
            ? DateTime.parse(map['updatedAt'] as String)
            : DateTime.now(),
        notificationsEnabled:
            map['notificationsEnabled'] as bool? ?? true,
      );

  UserProfileModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? notificationsEnabled,
  }) =>
      UserProfileModel(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        displayName: displayName ?? this.displayName,
        photoURL: photoURL ?? this.photoURL,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        notificationsEnabled:
            notificationsEnabled ?? this.notificationsEnabled,
      );
}

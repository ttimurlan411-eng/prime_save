import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<NotificationModel> _ref(String userId) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .withConverter<NotificationModel>(
            fromFirestore: (snap, _) =>
                NotificationModel.fromMap(snap.data()!, snap.id),
            toFirestore: (notification, _) => notification.toMap(),
          );

  Stream<List<NotificationModel>> watchNotifications(String userId) =>
      _ref(userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs.map((doc) => doc.data()).toList());

  Future<List<NotificationModel>> getNotifications(String userId) async {
    final snap = await _ref(userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  Future<void> addNotification(NotificationModel notification) async {
    await _ref(notification.userId).doc(notification.id).set(notification);
  }

  Future<void> markAsRead(String userId, String notificationId) async {
    await _ref(userId).doc(notificationId).update({'isRead': true});
  }

  Future<void> deleteNotification(
      String userId, String notificationId) async {
    await _ref(userId).doc(notificationId).delete();
  }

  Future<void> clearAll(String userId) async {
    final snap = await _ref(userId).get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> markAllAsRead(String userId) async {
    final snap =
        await _ref(userId).where('isRead', isEqualTo: false).get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}

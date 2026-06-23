import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/goals/models/goal_model.dart';

class GoalService {
  final FirebaseFirestore _firestore;

  GoalService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _goals => _firestore.collection('goals');

  Stream<List<GoalModel>> getGoals(String userId) {
    return _goals
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              return GoalModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              );
            }).toList());
  }

  Future<void> addGoal(Map<String, dynamic> data) async {
    await _goals.add(data);
  }

  Future<void> updateGoal(String id, Map<String, dynamic> data) async {
    await _goals.doc(id).update(data);
  }

  Future<void> deleteGoal(String id) async {
    await _goals.doc(id).delete();
  }
}

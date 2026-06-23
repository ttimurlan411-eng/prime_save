import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetService {
  final FirebaseFirestore _firestore;

  BudgetService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _budgets => _firestore.collection('budgets');

  Stream<QuerySnapshot> getBudgetsSnapshot(String userId) {
    return _budgets
        .where('userId', isEqualTo: userId)
        .orderBy('year', descending: true)
        .orderBy('month', descending: true)
        .snapshots();
  }

  Future<DocumentReference> addBudget(Map<String, dynamic> data) {
    return _budgets.add(data);
  }

  Future<void> updateBudget(String id, Map<String, dynamic> data) {
    return _budgets.doc(id).update(data);
  }

  Future<void> deleteBudget(String id) {
    return _budgets.doc(id).delete();
  }

  Stream<QuerySnapshot> getAllExpenses(String userId) {
    return _firestore
        .collection('expenses')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }
}

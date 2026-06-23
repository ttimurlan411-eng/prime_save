import 'package:cloud_firestore/cloud_firestore.dart';

enum BudgetStatus { safe, warning, critical }

class BudgetModel {
  final String id;
  final String userId;
  final int month;
  final int year;
  final double totalBudget;
  final double spentAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.month,
    required this.year,
    required this.totalBudget,
    this.spentAmount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  double get remainingAmount {
    final remaining = totalBudget - spentAmount;
    return remaining > 0 ? remaining : 0;
  }

  double get usagePercentage {
    if (totalBudget <= 0) return 0;
    return (spentAmount / totalBudget) * 100;
  }

  double get overBudgetAmount {
    if (spentAmount <= totalBudget) return 0;
    return spentAmount - totalBudget;
  }

  BudgetStatus get status {
    if (spentAmount >= totalBudget) return BudgetStatus.critical;
    if (usagePercentage >= 80) return BudgetStatus.warning;
    return BudgetStatus.safe;
  }

  bool get isOverBudget => spentAmount >= totalBudget;

  String get monthLabel {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return months[month - 1];
  }

  String get shortMonthLabel {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map, String id) {
    return BudgetModel(
      id: id,
      userId: map['userId'] as String,
      month: map['month'] as int,
      year: map['year'] as int,
      totalBudget: (map['totalBudget'] as num).toDouble(),
      spentAmount: (map['spentAmount'] as num?)?.toDouble() ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'month': month,
      'year': year,
      'totalBudget': totalBudget,
      'spentAmount': spentAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  BudgetModel copyWith({
    String? id,
    String? userId,
    int? month,
    int? year,
    double? totalBudget,
    double? spentAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      month: month ?? this.month,
      year: year ?? this.year,
      totalBudget: totalBudget ?? this.totalBudget,
      spentAmount: spentAmount ?? this.spentAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

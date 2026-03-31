import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

import '../screen_data_model/transaction.dart';

class IncomeExpensesState extends ChangeNotifier {
  static const String _collectionName = 'transaction';
  late String currentUserId = '';
  bool initialized = false;
  var startOfMonth = DateTime(DateTime.now().year, DateTime.now().month);
  var endOfMonth = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);

  // ignore: unused_field
  StreamSubscription<QuerySnapshot>? _incomeExpensesSub;
  List<FinancialTransaction> _transactions = [];
  List<FinancialTransaction> get transactions => _transactions;

  Future<void> init() async {
    await _incomeExpensesSub?.cancel();

    _incomeExpensesSub = FirebaseFirestore.instance
        .collection(_collectionName)
        .where('userId', isEqualTo: currentUserId)
        .where('date', isGreaterThanOrEqualTo: startOfMonth)
        .where('date', isLessThanOrEqualTo: endOfMonth)
        .snapshots()
        .listen((snapshot) {
      _transactions = snapshot.docs
          .map((doc) => FinancialTransaction.fromMap(doc.data()))
          .toList();

      notifyListeners();
    });
  }

  IncomeExpensesState setPeriod(DateTime startTime, DateTime endTime) {
    startOfMonth = startTime;
    endOfMonth = endTime;
    if (initialized) {
      init();
    }
    return this;
  }

  IncomeExpensesState withUser(String userId) {
    if (initialized && currentUserId == userId) {
      return this;
    }
    currentUserId = userId;
    initialized = true;
    init();
    return this;
  }

  Future<void> create(FinancialTransaction transaction) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(transaction.uuid)
        .set(transaction.toMap());
  }

  Future<FinancialTransaction> read(String id) async {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(id)
        .get();
    if (snapshot.exists) {
      return FinancialTransaction.fromMap(
          snapshot.data() as Map<String, dynamic>);
    }
    throw Exception('Transaction not found');
  }

  Future<void> update(FinancialTransaction transaction) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(transaction.uuid)
        .update(transaction.toMap());
  }

  Future<void> delete(FinancialTransaction transaction) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(transaction.uuid)
        .delete();
  }
}

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../screen_data_model/transaction.dart';

class IncomeExpensesState extends ChangeNotifier {
  IncomeExpensesState() {
    init();
  }

  static const String _collectionName = 'transaction';

  // ignore: unused_field
  StreamSubscription<QuerySnapshot>? _incomeExpensesSub;
  List<FinancialTransaction> _transactions = [];
  List<FinancialTransaction> get transactions => _transactions;

  // TODO: Performance improvement: get only current user transactions.
  Future<void> init() async {
    _incomeExpensesSub = FirebaseFirestore.instance
        .collection(_collectionName)
        .snapshots()
        .listen((snapshot) {
      _transactions = [];

      for (final document in snapshot.docs) {
        if (document.data().isEmpty) {
          _transactions = [];
          break;
        } else {
          _transactions.add(
            FinancialTransaction.fromMap(document.data()),
          );
        }
      }

      // Filter out transactions and show only the ones for current month.
      List<FinancialTransaction> currentMonthTransactions = [];
      for (FinancialTransaction transaction in _transactions) {
        if(transaction.date.month == DateTime.now().month) {
          currentMonthTransactions.add(transaction);
        }
      }
      _transactions = currentMonthTransactions;

      notifyListeners();
    });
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
      return FinancialTransaction.fromMap(snapshot.data() as Map<String, dynamic>);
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

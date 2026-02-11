// ignore_for_file: unused_field

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../screen_data_model/investment.dart';

class InvestmentState extends ChangeNotifier {
  static const String _collectionName = 'investment';

  late String currentUserId = '';
  bool initialized = false;

  StreamSubscription<QuerySnapshot>? _investmentsSubscription;
  List<Investment> _investments = [];
  List<Investment> get investments => _investments;

  Future<void> init() async {
    _investmentsSubscription = FirebaseFirestore.instance
        .collection(_collectionName)
        .where('createdBy', isEqualTo: currentUserId)
        .snapshots()
        .listen((snapshot) {
      _investments = snapshot.docs
          .map((doc) => Investment.fromMap(doc.data()))
          .toList();
      notifyListeners();
    });
  }

  InvestmentState withUser(String userId) {
    if (initialized) {
      return this;
    }
    currentUserId = userId;
    init();
    initialized = true;
    return this;
  }

  Future<void> create(Investment investment) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(investment.uuid)
        .set(investment.toMap());
  }

  Future<Investment> read(String id) async {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(id)
        .get();
    if (snapshot.exists) {
      return Investment.fromMap(snapshot.data() as Map<String, dynamic>);
    }
    throw Exception('Investment not found');
  }

  Future<void> update(Investment investment) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(investment.uuid)
        .update(investment.toMap());
  }

  Future<void> delete(Investment investment) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(investment.uuid)
        .delete();
  }
}

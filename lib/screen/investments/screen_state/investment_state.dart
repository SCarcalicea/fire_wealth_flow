// ignore_for_file: unused_field

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../screen_data_model/investment.dart';

class InvestmentState extends ChangeNotifier {
  InvestmentState() {
    init();
  }

  static const String _collectionName = 'investment';

  StreamSubscription<QuerySnapshot>? _investmentsSubscription;
  List<Investment> _investments = [];
  List<Investment> get investments => _investments;

  Future<void> init() async {
    _investmentsSubscription = FirebaseFirestore.instance
        .collection(_collectionName)
        .snapshots()
        .listen((snapshot) {
      _investments = [];
      for (final document in snapshot.docs) {
        if (document.data().isEmpty) {
          _investments = [];
          break;
        } else {
          _investments.add(Investment.fromMap(document.data()));
        }
      }
      notifyListeners();
    });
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

// ignore_for_file: unused_field

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../screen_data_model/asset.dart';

class AssetState extends ChangeNotifier {
  static const String _collectionName = 'asset';

  late String currentUserId = '';
  bool initialized = false;

  StreamSubscription<QuerySnapshot>? _assetSubscription;
  List<Asset> _asset = [];
  List<Asset> get asset => _asset;

  Future<void> init() async {
    _assetSubscription = FirebaseFirestore.instance
        .collection(_collectionName)
        .where('createdBy', isEqualTo: currentUserId)
        .snapshots()
        .listen((snapshot) {
      _asset = snapshot.docs
          .map((doc) => Asset.fromMap(doc.data()))
          .toList();
      notifyListeners();
    });
  }

  AssetState withUser(String userId) {
    if (initialized) {
      return this;
    }
    currentUserId = userId;
    init();
    initialized = true;
    return this;
  }

  Future<void> create(Asset asset) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(asset.uuid)
        .set(asset.toMap());
  }

  Future<Asset> read(String id) async {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(id)
        .get();
    if (snapshot.exists) {
      return Asset.fromMap(snapshot.data() as Map<String, dynamic>);
    }
    throw Exception('Investment not found');
  }

  Future<void> update(Asset asset) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(asset.uuid)
        .update(asset.toMap());
  }

  Future<void> delete(Asset asset) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(asset.uuid)
        .delete();
  }
}

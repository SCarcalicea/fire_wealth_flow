// ignore_for_file: unused_field

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../screen_data_model/asset.dart';

class AssetState extends ChangeNotifier {
  AssetState() {
    init();
  }

  static const String _collectionName = 'asset';

  StreamSubscription<QuerySnapshot>? _assetSubscription;
  List<Asset> _asset = [];
  List<Asset> get asset => _asset;

  Future<void> init() async {
    _assetSubscription = FirebaseFirestore.instance
        .collection(_collectionName)
        .snapshots()
        .listen((snapshot) {
      _asset = [];
      for (final document in snapshot.docs) {
        if (document.data().isEmpty) {
          _asset = [];
          break;
        } else {
          _asset.add(Asset.fromMap(document.data()));
        }
      }
      notifyListeners();
    });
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

// ignore_for_file: unused_field

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';

import '../screen_data_model/user_settings.dart';

class FireAuthState extends ChangeNotifier {
  FireAuthState() {
    init();
  }

  static const String _collectionName = 'user_settings';

  bool _loggedIn = false;
  bool get loggedIn => _loggedIn;

  String? _userId;
  String? get userId => _userId;

  String? _userName;
  String? get userName => _userName;

  StreamSubscription<QuerySnapshot>? _userSettingsSubscription;
  UserSettings? get userSettings => userSettingsList.firstWhereOrNull((element) => element.userId == _userId);
  List<UserSettings> userSettingsList = [];


  Future<void> init() async {
    FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null) {
        _loggedIn = true;
        _userId = user.uid;
        _userName = user.displayName;
        _subscribeToUserSettings();
      } else {
        _loggedIn = false;
        _userId = null;
        _userName = null;
        userSettingsList = [];
        _userSettingsSubscription?.cancel();
        _userSettingsSubscription = null;
      }
      notifyListeners();
    });
  }

  void _subscribeToUserSettings() {
    _userSettingsSubscription?.cancel();
    userSettingsList = [];
    if (_userId == null) {
      return;
    }
    _userSettingsSubscription = FirebaseFirestore.instance
        .collection(_collectionName)
        .where('userId', isEqualTo: _userId)
        .snapshots()
        .listen((snapshot) {
          userSettingsList = snapshot.docs
              .map((doc) => UserSettings.fromMap(doc.data()))
              .toList();
          notifyListeners();
        });
  }

  Future<void> create(UserSettings userSettings) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(userSettings.userId)
        .set(userSettings.toMap());
  }

  Future<UserSettings> read(String userId) async {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(userId)
        .get();
    if (snapshot.exists) {
      return UserSettings.fromMap(snapshot.data() as Map<String, dynamic>);
    }
    throw Exception('User Settings not found');
  }

  Future<void> update(UserSettings userSettings) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(userSettings.userId)
        .update(userSettings.toMap());
  }

  Future<void> delete(UserSettings userSettings) async {
    await FirebaseFirestore.instance
        .collection(_collectionName)
        .doc(userSettings.userId)
        .delete();
  }
}

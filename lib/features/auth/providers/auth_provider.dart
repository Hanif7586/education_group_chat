import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  User? _user;

  User? get user => _user;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
      if (user != null) {
        _setPresence(user.uid);
      }
    });
  }

  void _setPresence(String uid) {
    final userStatusRef = _db.ref().child('users/$uid');

    userStatusRef.onDisconnect().update({
      'status': 'offline',
      'lastActive': ServerValue.timestamp,
    }).then((_) {
      userStatusRef.update({
        'status': 'online',
        'lastActive': ServerValue.timestamp,
      });
    });
  }

  Future<void> signInAnonymously() async {
    try {
      await _auth.signInAnonymously();
    } catch (e) {
      print("Error signing in: $e");
    }
  }

  Future<void> signOut() async {
    if (_user != null) {
      await _db.ref().child('users/${_user!.uid}').update({
        'status': 'offline',
        'lastActive': ServerValue.timestamp,
      });
    }
    await _auth.signOut();
  }
}

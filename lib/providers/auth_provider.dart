import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Only the signed-in owner can enter edit mode / manage data.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    user = _service.current;
    _sub = _service.changes.listen((u) {
      user = u;
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<User?> _sub;
  User? user;

  bool get isAdmin => user != null;

  /// Returns null on success, or an error message.
  Future<String?> signIn(String email, String password) async {
    try {
      await _service.signIn(email, password);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Email ya password galat hai (ya ye user Firebase mein nahi bana).';
        case 'invalid-email':
          return 'Email ka format galat hai.';
        case 'operation-not-allowed':
          return 'Firebase mein Email/Password sign-in enable nahi hai.';
        case 'too-many-requests':
          return 'Bohat zyada koshishein. Thodi der baad try karo.';
        case 'network-request-failed':
          return 'Internet nahi hai.';
        default:
          return '${e.code}: ${e.message}';
      }
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() => _service.signOut();

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
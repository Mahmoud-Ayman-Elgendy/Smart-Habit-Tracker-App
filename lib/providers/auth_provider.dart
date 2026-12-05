import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.available}) {
    if (available) {
      _user = FirebaseAuth.instance.currentUser;
      _sub = FirebaseAuth.instance.authStateChanges().listen((u) {
        _user = u;
        notifyListeners();
      });
    }
  }

  /// false when Firebase is not configured -> app works in local mode.
  final bool available;

  StreamSubscription<User?>? _sub;
  User? _user;
  bool _guest = false;
  bool _busy = false;
  String? error;

  bool get busy => _busy;
  bool get loggedIn => _user != null;
  bool get isGuest => _guest;
  String get uid => _user?.uid ?? 'guest';
  String get email => _user?.email ?? '';
  String get displayName => _user?.displayName ?? '';
  bool get needsLogin => available && !loggedIn && !_guest;

  Future<bool> signIn(String email, String password) async {
    return _run(() async {
      final cred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      _user = cred.user;
    });
  }

  Future<bool> register(String name, String email, String password) async {
    return _run(() async {
      final cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      await cred.user?.updateDisplayName(name);
      await cred.user?.reload();
      _user = FirebaseAuth.instance.currentUser;
    });
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _user = null;
    _guest = false;
    notifyListeners();
  }

  void continueAsGuest() {
    _guest = true;
    notifyListeners();
  }

  void exitGuest() {
    _guest = false;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _message(e);
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in.';
      case 'weak-password':
        return 'Password is too weak (min 6 characters).';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return e.message ?? 'Authentication error.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

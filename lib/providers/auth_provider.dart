import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final NotificationService _notificationService;
  StreamSubscription<User?>? _authSub;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({
    AuthService? authService,
    NotificationService? notificationService,
  })  : _authService = authService ?? AuthService(),
        _notificationService = notificationService ?? NotificationService() {
    _listenToAuthChanges();
  }

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  void _listenToAuthChanges() {
    _authSub = _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser == null) {
        _user = null;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      try {
        _user = await _authService.fetchUserProfile(firebaseUser.uid) ??
            AppUser(
              uid: firebaseUser.uid,
              name: firebaseUser.displayName ?? 'Student',
              email: firebaseUser.email ?? '',
              createdAt: DateTime.now(),
            );
      } catch (_) {
        // Fallback to FirebaseAuth metadata if Firestore is offline.
        _user = AppUser(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'Student',
          email: firebaseUser.email ?? '',
          createdAt: DateTime.now(),
        );
      }

      _status = AuthStatus.authenticated;
      notifyListeners();
      unawaited(_notificationService.initForUser(firebaseUser.uid));
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _user = await _authService.signUp(
        name: name,
        email: email,
        password: password,
      );
      _status = AuthStatus.authenticated;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code, e.message);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong while creating your account.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _user = await _authService.login(email: email, password: password);
      _status = AuthStatus.authenticated;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code, e.message);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Unable to sign in. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code, e.message);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Could not send password reset email.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _errorMessage = null;
    await _authService.logout();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _friendlyAuthError(String code, String? fallback) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return fallback ?? 'Authentication failed.';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _notificationService.dispose();
    super.dispose();
  }
}

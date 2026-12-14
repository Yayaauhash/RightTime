import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/demo_user.dart';
import '../core/utils/form_validators.dart';

class AuthRepository extends ChangeNotifier {
  AuthRepository([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance {
    _subscription = _auth.authStateChanges().listen(_setCurrentUser);
  }

  final FirebaseAuth _auth;
  late final StreamSubscription<User?> _subscription;
  DemoUser? currentUser;

  Future<String?> getIdToken() async {
    final user = _auth.currentUser;
    return user == null ? null : await user.getIdToken();
  }

  Future<void> restoreSession() async {
    _setCurrentUser(await _auth.authStateChanges().first);
  }

  Future<DemoUser> register(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = FormValidators.email(normalizedEmail);
    final passwordError = FormValidators.password(password);
    if (emailError != null) throw DemoAuthException(emailError);
    if (passwordError != null) throw DemoAuthException(passwordError);

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const DemoAuthException(
            'Firebase did not return a user account.');
      }
      _setCurrentUser(user);
      return currentUser!;
    } on FirebaseAuthException catch (error) {
      throw DemoAuthException(_messageFor(error));
    }
  }

  Future<DemoUser> signIn(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = FormValidators.email(normalizedEmail);
    final passwordError = FormValidators.password(password);
    if (emailError != null) throw DemoAuthException(emailError);
    if (passwordError != null) throw DemoAuthException(passwordError);

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const DemoAuthException(
            'Firebase did not return a user account.');
      }
      _setCurrentUser(user);
      return currentUser!;
    } on FirebaseAuthException catch (error) {
      throw DemoAuthException(_messageFor(error));
    }
  }

  Future<void> resetPassword(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = FormValidators.email(normalizedEmail);
    if (emailError != null) throw DemoAuthException(emailError);
    try {
      await _auth.sendPasswordResetEmail(email: normalizedEmail);
    } on FirebaseAuthException catch (error) {
      throw DemoAuthException(_messageFor(error));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _setCurrentUser(null);
    } on FirebaseAuthException catch (error) {
      throw DemoAuthException(_messageFor(error));
    }
  }

  Future<void> deleteCurrentAccount() async {
    throw const DemoAuthException(
      'Account deletion needs a secure server-side cleanup process and is not '
      'available yet.',
    );
  }

  void _setCurrentUser(User? user) {
    currentUser =
        user == null ? null : DemoUser(uid: user.uid, email: user.email ?? '');
    notifyListeners();
  }

  String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Akun dengan email ini sudah terdaftar.';
      case 'invalid-email':
        return 'Masukkan alamat email yang valid.';
      case 'weak-password':
        return 'Gunakan kata sandi yang lebih kuat.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak benar.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return error.message ?? 'Autentikasi gagal (${error.code}).';
    }
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class DemoAuthException implements Exception {
  const DemoAuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

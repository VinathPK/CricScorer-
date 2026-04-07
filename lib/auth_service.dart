import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Current authenticated user (null if signed out).
  User? get currentUser => _auth.currentUser;

  /// UID of the current user, or null.
  String? get uid => _auth.currentUser?.uid;

  /// Stream that emits whenever the auth state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ═══════════════════════════════════════════════════
  // SIGN UP
  // ═══════════════════════════════════════════════════

  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthException(e));
    } catch (e) {
      final msg = e.toString();
      if (msg.toLowerCase().contains('pigeon')) {
         throw Exception('A network or server error occurred. Please check your connection.');
      }
      throw Exception('An unexpected error occurred: $msg');
    }
  }

  // ═══════════════════════════════════════════════════
  // SIGN IN
  // ═══════════════════════════════════════════════════

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthException(e));
    } catch (e) {
      final msg = e.toString();
      if (msg.toLowerCase().contains('pigeon')) {
         throw Exception('A network or server error occurred. Please check your connection.');
      }
      throw Exception('An unexpected error occurred: $msg');
    }
  }

  // ═══════════════════════════════════════════════════
  // SIGN OUT
  // ═══════════════════════════════════════════════════

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ═══════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════

  /// Converts FirebaseAuthException codes into user-friendly messages.
  String _mapAuthException(FirebaseAuthException e) {
    debugPrint('AuthException code: ${e.code}');
    switch (e.code) {
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'channel-error':
        return 'Connection error. Please check your internet connection.';
      default:
        // Hide ugly pigeon exceptions from the end user
        final msg = e.message ?? e.toString();
        if (msg.toLowerCase().contains('pigeon')) {
           return 'A network or server error occurred. Please check your connection.';
        }
        return msg;
    }
  }
}

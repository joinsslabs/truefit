// Firebase Authentication service supporting Google (Gmail) Sign-In and Email/Password across Web & Android.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';
import 'models.dart';

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);
  @override
  String toString() => message;
}

class AuthService {
  static bool _ready = false;

  // Web OAuth Client ID (client_type 3 from google-services.json) required for Android Google Sign-In
  static const _androidServerClientId =
      '718621617868-pfl9kooa4qev2gdcmd0qabbqrl3s3sc0.apps.googleusercontent.com';

  static Future<void> init() async {
    if (_ready) return;
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    if (!kIsWeb) {
      await GoogleSignIn.instance.initialize(serverClientId: _androidServerClientId);
    }
    _ready = true;
  }

  static UserAccount? currentAccount() {
    if (!_ready) return null;
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return null;
    return _toAccount(u);
  }

  static UserAccount _toAccount(User u, {String? fallbackName}) {
    final email = u.email ?? '';
    final rawName = (u.displayName ?? '').trim();
    final inferred = rawName.isNotEmpty
        ? rawName
        : (fallbackName?.trim().isNotEmpty == true
            ? fallbackName!.trim()
            : _nameFromEmail(email));
    final isGoogle = u.providerData.any((p) => p.providerId == 'google.com');
    return UserAccount(
      inferred,
      email,
      isGuest: u.isAnonymous,
      photoUrl: u.photoURL,
      provider: u.isAnonymous ? 'guest' : (isGoogle ? 'google' : 'email'),
    );
  }

  static String _nameFromEmail(String email) {
    final prefix = email.split('@').first;
    final words = prefix
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
    return words.isEmpty ? 'Atelier Client' : words;
  }

  static String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address (e.g. name@gmail.com).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Double-check your details or sign in with Google.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Try signing in or Continue with Google.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Google sign-in was cancelled.';
      case 'popup-blocked':
        return 'Your browser blocked the Google sign-in popup. Please allow popups and try again.';
      case 'unauthorized-domain':
        return 'This domain is not yet authorized in Firebase Auth. Please contact support.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return e.message ?? 'Authentication failed (${e.code}). Please try again.';
    }
  }

  /// Sign in or sign up with Google (Gmail).
  static Future<UserAccount> signInWithGoogle() async {
    await init();
    try {
      final UserCredential cred;
      if (kIsWeb) {
        final provider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile')
          ..setCustomParameters({'prompt': 'select_account'});
        cred = await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        final googleUser = await GoogleSignIn.instance.authenticate();
        final googleAuth = googleUser.authentication;
        if (googleAuth.idToken == null) {
          throw const AuthFailure('Could not retrieve Google ID token. Please try again.');
        }
        final credential = GoogleAuthProvider.credential(idToken: googleAuth.idToken);
        cred = await FirebaseAuth.instance.signInWithCredential(credential);
      }
      final u = cred.user;
      if (u == null) throw const AuthFailure('Google sign-in did not return a user.');
      return _toAccount(u);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_friendlyError(e));
    } on AuthFailure {
      rethrow;
    } catch (e) {
      final msg = e.toString();
      if (msg.toLowerCase().contains('cancel')) {
        throw const AuthFailure('Google sign-in was cancelled.');
      }
      throw AuthFailure('Could not sign in with Google right now. $msg');
    }
  }

  /// Sign in with Email & Password.
  static Future<UserAccount> signInWithEmail(String email, String password) async {
    await init();
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final u = cred.user;
      if (u == null) throw const AuthFailure('Sign-in failed. Please try again.');
      return _toAccount(u);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_friendlyError(e));
    }
  }

  /// Sign up with Full Name, Email & Password.
  static Future<UserAccount> signUpWithEmail(String fullName, String email, String password) async {
    await init();
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final u = cred.user;
      if (u == null) throw const AuthFailure('Account creation failed. Please try again.');
      final cleanName = fullName.trim();
      if (cleanName.isNotEmpty) {
        await u.updateDisplayName(cleanName);
        await u.reload();
      }
      return _toAccount(FirebaseAuth.instance.currentUser ?? u, fallbackName: cleanName);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_friendlyError(e));
    }
  }

  /// Send a real password reset email via Firebase Auth.
  static Future<void> sendPasswordReset(String email) async {
    await init();
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_friendlyError(e));
    }
  }

  static Future<void> signOut() async {
    if (!_ready) return;
    try {
      if (!kIsWeb) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }

  /// Permanently deletes the signed-in user's Firebase Auth account (Play Store policy requirement).
  static Future<void> deleteAccount() async {
    await init();
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    try {
      await u.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw const AuthFailure('For security, please sign out and sign back in once, then tap Delete Account again.');
      }
      throw AuthFailure(_friendlyError(e));
    }
  }
}

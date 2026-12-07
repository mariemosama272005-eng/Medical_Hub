import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:medical_hub/firebase_options.dart';

class AdminAuthRepository {
  AdminAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const String _googleWebClientId =
      '407375602384-jkgfid00pp1gqre2k2j6mhlvmcke845e.apps.googleusercontent.com';

  static Future<void>? _googleInitFuture;

  bool get _isMobileOrAppleNative =>
      !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS);

  bool get _isAppleNativePlatform =>
      !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _ensureGoogleInitialized() {
    return _googleInitFuture ??= GoogleSignIn.instance.initialize(
      clientId: _isAppleNativePlatform
          ? DefaultFirebaseOptions.ios.iosClientId
          : null,
      serverClientId: _googleWebClientId,
    );
  }

  Future<void> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _verifyAdminRole(cred.user);
    } on FirebaseAuthException catch (e) {
      debugPrint('AUTH ERROR: ${e.code} | ${e.message}');
      throw _mapError(e.code);
    } on FirebaseException catch (e) {
      debugPrint('FIRESTORE ERROR: ${e.code} | ${e.message}');
      throw 'Database error (${e.code}).';
    }
  }

  Future<void> loginWithGoogle() async {
    try {
      final UserCredential cred;
      if (kIsWeb) {
        final provider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile');
        cred = await _auth.signInWithPopup(provider);
      } else if (_isMobileOrAppleNative) {
        await _ensureGoogleInitialized();
        if (!GoogleSignIn.instance.supportsAuthenticate()) {
          throw 'Google Sign-In is not supported on this device.';
        }
        final account = await GoogleSignIn.instance.authenticate(
          scopeHint: const ['email', 'profile'],
        );
        final idToken = account.authentication.idToken;
        String? accessToken;
        try {
          final authz = await account.authorizationClient.authorizationForScopes(
            const ['email', 'profile'],
          );
          accessToken = authz?.accessToken;
        } catch (_) {
          // idToken alone is sufficient for Firebase GoogleAuthProvider.credential.
        }
        if (idToken == null && accessToken == null) {
          throw 'Failed to obtain Google authentication tokens.';
        }
        final credential = GoogleAuthProvider.credential(
          idToken: idToken,
          accessToken: accessToken,
        );
        cred = await _auth.signInWithCredential(credential);
      } else {
        throw 'Google Sign-In is supported on Web, Android, iOS, and macOS.';
      }

      await _verifyAdminRole(cred.user);
    } on GoogleSignInException catch (e) {
      debugPrint('GOOGLE SIGN-IN ERROR: ${e.code} | ${e.description}');
      throw _mapGoogleSignInError(e);
    } on FirebaseAuthException catch (e) {
      debugPrint('GOOGLE FIREBASE AUTH ERROR: ${e.code} | ${e.message}');
      throw _mapError(e.code);
    } on FirebaseException catch (e) {
      debugPrint('FIRESTORE ERROR: ${e.code} | ${e.message}');
      throw 'Database error (${e.code}).';
    }
  }


  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      debugPrint('PASSWORD RESET ERROR: ${e.code} | ${e.message}');
      if (e.code == 'user-not-found') return;
      throw _mapError(e.code);
    }
  }

  Future<void> logout() => _signOutAllProviders();


  Future<void> _verifyAdminRole(User? user) async {
    if (user == null) {
      throw 'Authentication failed. Please try again.';
    }

    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      if (doc.data()?['role'] == 'admin') return;
    } catch (_) {
      await _signOutAllProviders();
      rethrow;
    }

    await _signOutAllProviders();
    throw 'This account does not have admin access.';
  }

  Future<void> _signOutAllProviders() async {
    await _auth.signOut();
    if (_isMobileOrAppleNative && _googleInitFuture != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Ignore if Google session was not active.
      }
    }
  }

  String _mapGoogleSignInError(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Google sign-in was cancelled.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Google sign-in was interrupted. Please try again.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Google Sign-In is not configured for this platform yet.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google Sign-In prompt could not be displayed.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Sign-In provider configuration error.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'Google account mismatch. Please try again.';
      case GoogleSignInExceptionCode.unknownError:
        return 'Google sign-in failed. Please try again.';
    }
  }

  String _mapError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
      case 'web-context-cancelled':
        return 'Sign-in was cancelled.';
      case 'popup-blocked':
        return 'Sign-in popup was blocked by your browser. Please allow popups and try again.';
      case 'operation-not-allowed':
        return 'This sign-in provider is not enabled in Firebase Authentication yet.';
      case 'unauthorized-domain':
        return 'This domain is not authorized in Firebase Authentication settings.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:medical_hub/firebase_options.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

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

  /// Signs in with Email & Password and verifies `users/{uid}.role == 'admin'`.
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

  /// Signs in with Google using the existing Firebase project and verifies admin role.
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

  /// Signs in with Apple using Firebase Authentication and verifies admin role.
  Future<void> loginWithApple() async {
    try {
      final UserCredential cred;
      if (kIsWeb) {
        final provider = AppleAuthProvider()
          ..addScope('email')
          ..addScope('name');
        cred = await _auth.signInWithPopup(provider);
      } else if (_isAppleNativePlatform) {
        final available = await SignInWithApple.isAvailable();
        if (!available) {
          throw 'Sign in with Apple is not available on this device.';
        }
        final rawNonce = _generateNonce();
        final hashedNonce = _sha256ofString(rawNonce);

        final appleCred = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: hashedNonce,
        );

        final idToken = appleCred.identityToken;
        if (idToken == null || idToken.isEmpty) {
          throw 'Failed to retrieve Apple identity token.';
        }

        final oauthCredential = OAuthProvider('apple.com').credential(
          idToken: idToken,
          rawNonce: rawNonce,
        );
        cred = await _auth.signInWithCredential(oauthCredential);
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final provider = AppleAuthProvider()
          ..addScope('email')
          ..addScope('name');
        cred = await _auth.signInWithProvider(provider);
      } else {
        throw 'Apple Sign-In is supported on Web, iOS, macOS, and Android.';
      }

      await _verifyAdminRole(cred.user);
    } on SignInWithAppleAuthorizationException catch (e) {
      debugPrint('APPLE SIGN-IN ERROR: ${e.code} | ${e.message}');
      throw _mapAppleSignInError(e);
    } on SignInWithAppleException catch (e) {
      debugPrint('APPLE SIGN-IN EXCEPTION: $e');
      throw 'Apple Sign-In could not be completed. Please try again.';
    } on FirebaseAuthException catch (e) {
      debugPrint('APPLE FIREBASE AUTH ERROR: ${e.code} | ${e.message}');
      throw _mapError(e.code);
    } on FirebaseException catch (e) {
      debugPrint('FIRESTORE ERROR: ${e.code} | ${e.message}');
      throw 'Database error (${e.code}).';
    }
  }

  /// Sends a password reset email via Firebase Authentication.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      debugPrint('PASSWORD RESET ERROR: ${e.code} | ${e.message}');
      throw _mapError(e.code);
    }
  }

  Future<void> logout() => _signOutAllProviders();

  Future<void> _verifyAdminRole(User? user) async {
    if (user == null) {
      throw 'Authentication failed. Please try again.';
    }
    final doc = await _db.collection('users').doc(user.uid).get();
    if (doc.data()?['role'] != 'admin') {
      await _signOutAllProviders();
      throw 'This account does not have admin access.';
    }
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

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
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

  String _mapAppleSignInError(SignInWithAppleAuthorizationException e) {
    switch (e.code) {
      case AuthorizationErrorCode.canceled:
        return 'Apple sign-in was cancelled.';
      case AuthorizationErrorCode.failed:
      case AuthorizationErrorCode.invalidResponse:
      case AuthorizationErrorCode.notHandled:
      case AuthorizationErrorCode.notInteractive:
      case AuthorizationErrorCode.unknown:
      case AuthorizationErrorCode.credentialExport:
      case AuthorizationErrorCode.credentialImport:
      case AuthorizationErrorCode.matchedExcludedCredential:
        return 'Apple sign-in could not be completed. Verify Apple Sign-In configuration in Firebase and Apple Developer Console.';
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

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medical_hub/core/routes/app_routes.dart';
import 'package:medical_hub/feature/admin/auth/data/admin_auth_repository.dart';
import 'package:medical_hub/feature/admin/auth/ui/admin_login_screen.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/medical_heart_logo.dart';

class FakeAdminAuthRepository implements AdminAuthRepository {
  int emailLoginCalls = 0;
  int googleLoginCalls = 0;
  int appleLoginCalls = 0;
  int resetCalls = 0;

  String? lastEmail;
  String? lastPassword;
  String? lastResetEmail;

  Completer<void>? pendingLogin;
  Object? errorToThrow;

  @override
  Future<void> login(String email, String password) async {
    emailLoginCalls++;
    lastEmail = email;
    lastPassword = password;
    if (pendingLogin != null) {
      await pendingLogin!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> loginWithGoogle() async {
    googleLoginCalls++;
    if (pendingLogin != null) {
      await pendingLogin!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> loginWithApple() async {
    appleLoginCalls++;
    if (pendingLogin != null) {
      await pendingLogin!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetCalls++;
    lastResetEmail = email;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> logout() async {}
}

Widget _buildTestApp(FakeAdminAuthRepository repo) {
  final router = GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => AdminLoginScreen(repository: repo),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, _) => const Scaffold(
          body: Center(child: Text('Admin Dashboard Destination')),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  testWidgets('renders MediCare branding, heart logo, and ordered controls', (
    tester,
  ) async {
    final repo = FakeAdminAuthRepository();
    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(MedicalHeartLogo), findsOneWidget);
    expect(find.text('MediCare'), findsOneWidget);
    expect(find.text('Admin Panel'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('OR'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);

    // Verify top-to-bottom visual ordering
    final emailY = tester.getTopLeft(find.text('Email Address')).dy;
    final passwordY = tester.getTopLeft(find.text('Password')).dy;
    final forgotY = tester.getTopLeft(find.text('Forgot Password?')).dy;
    final loginY = tester.getTopLeft(find.text('Login')).dy;
    final orY = tester.getTopLeft(find.text('OR')).dy;
    final googleY = tester.getTopLeft(find.text('Continue with Google')).dy;
    final appleY = tester.getTopLeft(find.text('Continue with Apple')).dy;

    expect(emailY, lessThan(passwordY));
    expect(passwordY, lessThan(forgotY));
    expect(forgotY, lessThan(loginY));
    expect(loginY, lessThan(orY));
    expect(orY, lessThan(googleY));
    expect(googleY, lessThan(appleY));
  });

  testWidgets('validates email and password before submitting', (tester) async {
    final repo = FakeAdminAuthRepository();
    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(repo.emailLoginCalls, 0);
  });

  testWidgets('email login navigates to dashboard on success', (tester) async {
    final repo = FakeAdminAuthRepository();
    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'admin@medicare.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(repo.emailLoginCalls, 1);
    expect(repo.lastEmail, 'admin@medicare.com');
    expect(repo.lastPassword, 'secret123');
    expect(find.text('Admin Dashboard Destination'), findsOneWidget);
  });

  testWidgets('Google Sign-In navigates to dashboard on success', (
    tester,
  ) async {
    final repo = FakeAdminAuthRepository();
    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(repo.googleLoginCalls, 1);
    expect(find.text('Admin Dashboard Destination'), findsOneWidget);
  });

  testWidgets('Apple Sign-In navigates to dashboard on success', (
    tester,
  ) async {
    final repo = FakeAdminAuthRepository();
    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.text('Continue with Apple'));
    await tester.tap(find.text('Continue with Apple'));
    await tester.pumpAndSettle();

    expect(repo.appleLoginCalls, 1);
    expect(find.text('Admin Dashboard Destination'), findsOneWidget);
  });

  testWidgets('shows error banner on failure and prevents duplicate requests', (
    tester,
  ) async {
    final repo = FakeAdminAuthRepository()
      ..pendingLogin = Completer<void>()
      ..errorToThrow = 'This account does not have admin access.';

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    // While loading, tapping Apple or Login should be ignored
    await tester.tap(find.text('Continue with Apple'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(repo.googleLoginCalls, 1);
    expect(repo.appleLoginCalls, 0);
    expect(repo.emailLoginCalls, 0);

    repo.pendingLogin!.complete();
    await tester.pumpAndSettle();

    expect(find.text('This account does not have admin access.'), findsOneWidget);
    expect(find.text('Admin Dashboard Destination'), findsNothing);
  });

  testWidgets('Forgot Password sends reset email via repository', (
    tester,
  ) async {
    final repo = FakeAdminAuthRepository();
    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(
      find.byType(TextFormField).first,
      'dr.admin@medicare.com',
    );
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    await tester.tap(find.text('Send Link'));
    await tester.pumpAndSettle();

    expect(repo.resetCalls, 1);
    expect(repo.lastResetEmail, 'dr.admin@medicare.com');
    expect(
      find.textContaining('Password reset email sent to dr.admin@medicare.com'),
      findsOneWidget,
    );
  });

  testWidgets('responsive across mobile, tablet, and desktop without overflow',
      (tester) async {
    final repo = FakeAdminAuthRepository();
    for (final size in const [
      Size(360, 780),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_buildTestApp(repo));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
    }
  });
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medical_hub/core/routes/app_routes.dart';
import 'package:medical_hub/feature/admin/auth/ui/admin_login_screen.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/admin_dashboard_screen.dart';
import 'package:medical_hub/feature/admin/doctors/ui/doctors_screen.dart';
import 'package:medical_hub/feature/admin/shell/ui/admin_shell.dart';
import 'package:medical_hub/feature/admin/shell/ui/widgets/page_placeholder.dart';
import 'package:medical_hub/feature/admin/patients/ui/patients_screen.dart';
import 'package:medical_hub/feature/admin/appointments/ui/appointments_screen.dart';
import 'package:medical_hub/feature/admin/departments/ui/departments_screen.dart';
import 'package:medical_hub/feature/admin/reports/ui/reports_screen.dart';
import 'package:medical_hub/feature/admin/settings/ui/settings_screen.dart';

Page<void> _page(Widget child) => NoTransitionPage(child: child);

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.dashboard,
  redirect: (context, state) {
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    final onLogin = state.matchedLocation == AppRoutes.login;

    if (!loggedIn && !onLogin) return AppRoutes.login;
    if (loggedIn && onLogin) return AppRoutes.dashboard;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const AdminLoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          AdminShell(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          pageBuilder: (c, s) => _page(const AdminDashboardScreen()),
        ),
        GoRoute(
          path: AppRoutes.doctors,
          pageBuilder: (c, s) => _page(const DoctorsScreen()),
        ),
        GoRoute(
          path: AppRoutes.patients,
          pageBuilder: (c, s) => _page(const PatientsScreen()),
        ),
        GoRoute(
          path: AppRoutes.appointments,
          pageBuilder: (c, s) => _page(const AppointmentsScreen()),
        ),
        GoRoute(
          path: AppRoutes.departments,
          pageBuilder: (c, s) => _page(const DepartmentsScreen()),
        ),
        GoRoute(
          path: AppRoutes.reports,
          pageBuilder: (c, s) => _page(const ReportsScreen()),
        ),
        GoRoute(
          path: AppRoutes.settings,
          pageBuilder: (c, s) => _page(const SettingsScreen()),
        ),
      ],
    ),
  ],
);
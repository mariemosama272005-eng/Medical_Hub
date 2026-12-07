import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medical_hub/core/routes/app_routes.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';

class SidebarItem {
  const SidebarItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}

const sidebarItems = <SidebarItem>[
  SidebarItem('Dashboard', Icons.dashboard_outlined, AppRoutes.dashboard),
  SidebarItem('Doctors', Icons.medical_services_outlined, AppRoutes.doctors),
  SidebarItem('Patients', Icons.people_outline, AppRoutes.patients),
  SidebarItem(
      'Appointments', Icons.calendar_month_outlined, AppRoutes.appointments),
  SidebarItem('Departments', Icons.apartment_outlined, AppRoutes.departments),
  SidebarItem('Reports', Icons.bar_chart_outlined, AppRoutes.reports),
  SidebarItem('Settings', Icons.settings_outlined, AppRoutes.settings),
];

Future<void> _confirmLogout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(
            'Log out',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    ),
  );

  if (ok != true) return;

  await FirebaseAuth.instance.signOut();
  if (context.mounted) context.go(AppRoutes.login);
}

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.currentLocation,
    required this.collapsed,
  });

  final String currentLocation;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: collapsed ? 80 : 250,
      color: AppColors.navy,
      clipBehavior: Clip.hardEdge,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 4,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Logo(collapsed: collapsed),
          const SizedBox(height: AppSpacing.xl),
          for (final item in sidebarItems)
            _NavTile(
              item: item,
              selected: currentLocation.startsWith(item.route),
              collapsed: collapsed,
              onTap: () => context.go(item.route),
            ),
          const Spacer(),
          _NavTile(
            item: const SidebarItem('Logout', Icons.logout, AppRoutes.login),
            selected: false,
            collapsed: collapsed,
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.collapsed});

  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment:
      collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        const Icon(Icons.monitor_heart_rounded,
            color: AppColors.secondary, size: 34),
        if (!collapsed) ...[
          const SizedBox(width: AppSpacing.sm),
          const Flexible(
            child: Text(
              'MediCare',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final SidebarItem item;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : const Color(0xB3FFFFFF);

    final tile = Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 14,
          ),
          child: Row(
            mainAxisAlignment:
            collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(item.icon, color: color, size: 22),
              if (!collapsed) ...[
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: collapsed ? Tooltip(message: item.label, child: tile) : tile,
    );
  }
}
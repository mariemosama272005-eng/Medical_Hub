import 'package:flutter/material.dart';
import 'package:medical_hub/feature/admin/shell/ui/widgets/admin_sidebar.dart';
import 'package:medical_hub/feature/admin/shell/ui/widgets/admin_top_bar.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool? _userCollapsed;

  String get _title {
    for (final item in sidebarItems) {
      if (widget.location.startsWith(item.route)) return item.label;
    }
    return 'Dashboard';
  }

  @override
  Widget build(BuildContext context) {
    final autoCollapsed = MediaQuery.sizeOf(context).width < 1100;
    final collapsed = _userCollapsed ?? autoCollapsed;

    return Scaffold(
      body: Row(
        children: [
          AdminSidebar(
            currentLocation: widget.location,
            collapsed: collapsed,
          ),
          Expanded(
            child: Column(
              children: [
                AdminTopBar(
                  title: _title,
                  onMenuTap: () => setState(() => _userCollapsed = !collapsed),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
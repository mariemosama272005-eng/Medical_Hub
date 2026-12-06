import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/dashboard/data/dashboard_repository.dart';
import 'package:medical_hub/feature/admin/dashboard/logic/dashboard_cubit.dart';
import 'package:medical_hub/feature/admin/dashboard/logic/dashboard_state.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/widgets/Chart/appointments_chart.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/widgets/Chart/department_chart.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/widgets/dashboard_card.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/widgets/stat_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(DashboardRepository())..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  static const _sliceColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.warning,
    AppColors.lightBlue,
    AppColors.navy,
    AppColors.success,
    AppColors.error,
  ];

  String _money(double v) {
    final s = v.toStringAsFixed(v % 1 == 0 ? 0 : 2);
    return '\$${s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
  }

  List<DepartmentSlice> _slices(DashboardStats stats) {
    final all = stats.departments;
    // أول 5 أقسام، والباقي يتجمّع في "Others"
    final top = all.take(5).toList();
    final restCount = all.skip(5).fold<int>(0, (s, d) => s + d.patients);

    return [
      for (var i = 0; i < top.length; i++)
        DepartmentSlice(
          top[i].name,
          top[i].patients,
          _sliceColors[i % _sliceColors.length],
        ),
      if (restCount > 0)
        DepartmentSlice('Others', restCount, AppColors.textSecondary),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message,
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => context.read<DashboardCubit>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final stats = state is DashboardLoaded ? state.stats : null;
        String count(int? n) => n == null ? '...' : n.toString();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final wide = width >= 900;

              const gap = AppSpacing.md;
              final columns = width >= 1000 ? 4 : (width >= 560 ? 2 : 1);
              final cardWidth = (width - gap * (columns - 1)) / columns;

              final cards = [
                StatCard(
                  label: 'Total Patients',
                  value: count(stats?.patients),
                  icon: Icons.people_alt_outlined,
                  color: AppColors.primary,
                ),
                StatCard(
                  label: 'Total Doctors',
                  value: count(stats?.doctors),
                  icon: Icons.medical_services_outlined,
                  color: AppColors.secondary,
                ),
                StatCard(
                  label: 'Total Appointments',
                  value: count(stats?.appointments),
                  icon: Icons.calendar_month_outlined,
                  color: AppColors.warning,
                ),
                StatCard(
                  label: 'Total Revenue',
                  value: stats == null ? '...' : _money(stats.revenue),
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.navy,
                ),
              ];

              const loader = Center(child: CircularProgressIndicator());

              final lineChart = DashboardCard(
                title: 'Appointments Overview',
                child: stats == null
                    ? loader
                    : AppointmentsChart(
                  labels: stats.monthLabels,
                  values: stats.monthValues,
                ),
              );
              final pieChart = DashboardCard(
                title: 'Patient by Department',
                child: stats == null
                    ? loader
                    : DepartmentChart(slices: _slices(stats)),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final c in cards)
                        SizedBox(width: cardWidth, child: c),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: lineChart),
                        const SizedBox(width: gap),
                        Expanded(flex: 2, child: pieChart),
                      ],
                    )
                  else ...[
                    lineChart,
                    const SizedBox(height: gap),
                    pieChart,
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}
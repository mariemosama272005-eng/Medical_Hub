import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/core/utils/formatters.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointments_repository.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/widgets/dashboard_card.dart';
import 'package:medical_hub/feature/admin/dashboard/ui/widgets/stat_card.dart';
import 'package:medical_hub/feature/admin/reports/data/report_summary.dart';
import 'package:medical_hub/feature/admin/reports/logic/reports_cubit.dart';
import 'package:medical_hub/feature/admin/reports/logic/reports_state.dart';
import 'package:medical_hub/feature/admin/reports/ui/widgets/visits_bar_chart.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsCubit(AppointmentsRepository()),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  static const _ranges = {
    7: 'Last 7 days',
    30: 'Last 30 days',
    90: 'Last 90 days',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        if (state is ReportsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ReportsError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        final loaded = state as ReportsLoaded;
        final summary = ReportSummary.from(loaded.appointments, loaded.days);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Reports',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final e in _ranges.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected: loaded.days == e.key,
                          onSelected: (_) =>
                              context.read<ReportsCubit>().setRange(e.key),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  const gap = AppSpacing.md;
                  final columns = width >= 1000 ? 4 : (width >= 560 ? 2 : 1);
                  final cardWidth = (width - gap * (columns - 1)) / columns;

                  final cards = [
                    StatCard(
                      label: 'Total Appointments',
                      value: summary.total.toString(),
                      icon: Icons.calendar_month_outlined,
                      color: AppColors.primary,
                    ),
                    StatCard(
                      label: 'Revenue',
                      value: formatMoney(summary.revenue),
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppColors.navy,
                    ),
                    StatCard(
                      label: 'Completed',
                      value: summary.completed.toString(),
                      icon: Icons.check_circle_outline,
                      color: AppColors.success,
                    ),
                    StatCard(
                      label: 'Cancelled',
                      value: summary.cancelled.toString(),
                      icon: Icons.cancel_outlined,
                      color: AppColors.error,
                    ),
                  ];

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final c in cards)
                        SizedBox(width: cardWidth, child: c),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              DashboardCard(
                title: loaded.days <= 30
                    ? 'Appointments per day'
                    : 'Appointments per week',
                height: 360,
                child: VisitsBarChart(
                  labels: summary.labels,
                  values: summary.values,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
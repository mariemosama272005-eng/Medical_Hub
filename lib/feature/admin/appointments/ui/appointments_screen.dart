import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointments_repository.dart';
import 'package:medical_hub/feature/admin/appointments/logic/appointments_cubit.dart';
import 'package:medical_hub/feature/admin/appointments/logic/appointments_state.dart';
import 'package:medical_hub/feature/admin/appointments/ui/widgets/appointments_table.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppointmentsCubit(AppointmentsRepository()),
      child: const _AppointmentsView(),
    );
  }
}

class _AppointmentsView extends StatefulWidget {
  const _AppointmentsView();

  @override
  State<_AppointmentsView> createState() => _AppointmentsViewState();
}

class _AppointmentsViewState extends State<_AppointmentsView> {
  String _query = '';
  AppointmentStatus? _statusFilter; // null = All

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _changeStatus(Appointment a, AppointmentStatus s) async {
    if (a.status == s) return;
    try {
      await context.read<AppointmentsCubit>().updateStatus(a.id, s);
    } catch (e) {
      debugPrint('UPDATE STATUS ERROR: $e');
      if (mounted) _toast('Could not update status.');
    }
  }

  Future<void> _confirmDelete(Appointment a) async {
    final cubit = context.read<AppointmentsCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete appointment?'),
        content: const Text('This appointment will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await cubit.delete(a.id);
    } catch (e) {
      debugPrint('DELETE APPOINTMENT ERROR: $e');
      if (mounted) _toast('Could not delete.');
    }
  }

  List<Appointment> _filter(List<Appointment> all) {
    final q = _query.trim().toLowerCase();
    return all.where((a) {
      if (_statusFilter != null && a.status != _statusFilter) return false;
      if (q.isEmpty) return true;
      return a.patientName.toLowerCase().contains(q) ||
          a.doctorName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Appointments',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              SizedBox(
                width: 280,
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search patient or doctor...',
                    hintStyle:
                    const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              for (final s in AppointmentStatus.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: _statusFilter == s,
                  onSelected: (_) => setState(() => _statusFilter = s),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          BlocBuilder<AppointmentsCubit, AppointmentsState>(
            builder: (context, state) {
              if (state is AppointmentsLoading) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is AppointmentsError) {
                return _Message(
                  icon: Icons.error_outline,
                  text: state.message,
                );
              }

              final all = (state as AppointmentsLoaded).appointments;
              if (all.isEmpty) {
                return const _Message(
                  icon: Icons.calendar_month_outlined,
                  text: 'No appointments yet',
                );
              }

              final shown = _filter(all);
              if (shown.isEmpty) {
                return const _Message(
                  icon: Icons.search_off,
                  text: 'No appointments match your filters',
                );
              }

              return AppointmentsTable(
                appointments: shown,
                onStatusChanged: _changeStatus,
                onDelete: _confirmDelete,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: AppColors.lightBlue),
          const SizedBox(height: AppSpacing.sm),
          Text(text, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
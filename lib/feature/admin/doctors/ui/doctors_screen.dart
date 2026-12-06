import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/doctors/data/doctor_model.dart';
import 'package:medical_hub/feature/admin/doctors/data/doctors_repository.dart';
import 'package:medical_hub/feature/admin/doctors/logic/doctors_cubit.dart';
import 'package:medical_hub/feature/admin/doctors/logic/doctors_state.dart';
import 'package:medical_hub/feature/admin/doctors/ui/widgets/doctor_form_dialog.dart';
import 'package:medical_hub/feature/admin/doctors/ui/widgets/doctors_table.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoctorsCubit(DoctorsRepository()),
      child: const _DoctorsView(),
    );
  }
}

class _DoctorsView extends StatefulWidget {
  const _DoctorsView();

  @override
  State<_DoctorsView> createState() => _DoctorsViewState();
}

class _DoctorsViewState extends State<_DoctorsView> {
  String _query = '';

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _openForm({Doctor? doctor}) async {
    final cubit = context.read<DoctorsCubit>();
    final result = await showDialog<Doctor>(
      context: context,
      builder: (_) => DoctorFormDialog(doctor: doctor),
    );
    if (result == null) return;

    try {
      if (doctor == null) {
        await cubit.add(result);
      } else {
        await cubit.update(result);
      }
    } catch (e) {
      debugPrint('SAVE DOCTOR ERROR: $e');
      if (mounted) _toast('Could not save. Check your connection or rules.');
    }
  }

  Future<void> _confirmDelete(Doctor doctor) async {
    final cubit = context.read<DoctorsCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete doctor?'),
        content: Text('${doctor.name} will be removed permanently.'),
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
      await cubit.delete(doctor.id);
    } catch (e) {
      debugPrint('DELETE DOCTOR ERROR: $e');
      if (mounted) _toast('Could not delete.');
    }
  }

  List<Doctor> _filter(List<Doctor> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((d) =>
    d.name.toLowerCase().contains(q) ||
        d.specialty.toLowerCase().contains(q))
        .toList();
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
                  'Doctors Management',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              SizedBox(
                width: 260,
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search doctors...',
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
              const SizedBox(width: AppSpacing.md),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Add Doctor'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          BlocBuilder<DoctorsCubit, DoctorsState>(
            builder: (context, state) {
              if (state is DoctorsLoading) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is DoctorsError) {
                return _Message(
                  icon: Icons.error_outline,
                  text: state.message,
                );
              }

              final all = (state as DoctorsLoaded).doctors;
              if (all.isEmpty) {
                return _Message(
                  icon: Icons.medical_services_outlined,
                  text: 'No doctors yet',
                  action: ElevatedButton(
                    onPressed: () => _openForm(),
                    child: const Text('Add your first doctor'),
                  ),
                );
              }

              final shown = _filter(all);
              if (shown.isEmpty) {
                return const _Message(
                  icon: Icons.search_off,
                  text: 'No doctors match your search',
                );
              }

              return DoctorsTable(
                doctors: shown,
                onEdit: (d) => _openForm(doctor: d),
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
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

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
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}
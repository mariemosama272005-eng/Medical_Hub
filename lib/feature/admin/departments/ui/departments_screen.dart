import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/departments/data/department_model.dart';
import 'package:medical_hub/feature/admin/departments/data/departments_repository.dart';
import 'package:medical_hub/feature/admin/departments/logic/departments_cubit.dart';
import 'package:medical_hub/feature/admin/departments/logic/departments_state.dart';
import 'package:medical_hub/feature/admin/departments/ui/widgets/department_card.dart';
import 'package:medical_hub/feature/admin/departments/ui/widgets/department_form_dialog.dart';

class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DepartmentsCubit(DepartmentsRepository()),
      child: const _DepartmentsView(),
    );
  }
}

class _DepartmentsView extends StatelessWidget {
  const _DepartmentsView();

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _openForm(BuildContext context, {Department? department}) async {
    final cubit = context.read<DepartmentsCubit>();
    final result = await showDialog<Department>(
      context: context,
      builder: (_) => DepartmentFormDialog(department: department),
    );
    if (result == null || !context.mounted) return;

    final state = cubit.state;
    if (state is DepartmentsLoaded) {
      final key = result.name.toLowerCase();
      final exists = state.departments.any(
            (d) => d.id != result.id && d.name.trim().toLowerCase() == key,
      );
      if (exists) {
        _toast(context, 'A department with this name already exists.');
        return;
      }
    }

    try {
      if (department == null) {
        await cubit.add(result);
      } else {
        await cubit.update(result);
      }
    } catch (e) {
      debugPrint('SAVE DEPARTMENT ERROR: $e');
      if (context.mounted) _toast(context, 'Could not save department.');
    }
  }

  Future<void> _confirmDelete(BuildContext context, Department d) async {
    final cubit = context.read<DepartmentsCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete department?'),
        content: Text(
          '"${d.name}" will be removed. Doctors in this department '
              'will not be deleted.',
        ),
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
      await cubit.delete(d.id);
    } catch (e) {
      debugPrint('DELETE DEPARTMENT ERROR: $e');
      if (context.mounted) _toast(context, 'Could not delete.');
    }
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
                  'Departments',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Department'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          BlocBuilder<DepartmentsCubit, DepartmentsState>(
            builder: (context, state) {
              if (state is DepartmentsLoading) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is DepartmentsError) {
                return _Message(
                  icon: Icons.error_outline,
                  text: state.message,
                );
              }

              final loaded = state as DepartmentsLoaded;
              if (loaded.departments.isEmpty) {
                return _Message(
                  icon: Icons.apartment_outlined,
                  text: 'No departments yet',
                  action: ElevatedButton(
                    onPressed: () => _openForm(context),
                    child: const Text('Add your first department'),
                  ),
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  const gap = AppSpacing.md;
                  final width = constraints.maxWidth;
                  final columns = width >= 1000 ? 3 : (width >= 600 ? 2 : 1);
                  final cardWidth = (width - gap * (columns - 1)) / columns;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final d in loaded.departments)
                        SizedBox(
                          width: cardWidth,
                          child: DepartmentCard(
                            department: d,
                            doctorCount: loaded.doctorsIn(d),
                            onEdit: () => _openForm(context, department: d),
                            onDelete: () => _confirmDelete(context, d),
                          ),
                        ),
                    ],
                  );
                },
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
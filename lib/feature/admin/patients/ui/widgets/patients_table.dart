import 'package:flutter/material.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';

class PatientsTable extends StatelessWidget {
  const PatientsTable({super.key, required this.patients});

  final List<Patient> patients;

  static const _headerStyle = TextStyle(
    color: AppColors.textSecondary,
    fontWeight: FontWeight.w700,
    fontSize: 13,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text('Name', style: _headerStyle)),
                Expanded(flex: 3, child: Text('Email', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Phone', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Joined', style: _headerStyle)),
              ],
            ),
          ),
          for (final p in patients) ...[
            const Divider(height: 1, color: AppColors.border),
            _Row(patient: p),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.patient});

  final Patient patient;

  String _date(DateTime? d) =>
      d == null ? '-' : '${d.day}/${d.month}/${d.year}';

  String _orDash(String v) => v.isEmpty ? '-' : v;

  @override
  Widget build(BuildContext context) {
    final label = patient.name.isNotEmpty ? patient.name : patient.email;
    final initial = label.isEmpty ? '?' : label[0].toUpperCase();

    const secondary = TextStyle(color: AppColors.textSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm + 4,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.lightBlue,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Text(
                    patient.name.isEmpty ? 'Unnamed' : patient.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _orDash(patient.email),
              overflow: TextOverflow.ellipsis,
              style: secondary,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _orDash(patient.phone),
              overflow: TextOverflow.ellipsis,
              style: secondary,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(_date(patient.createdAt), style: secondary),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';

Color statusColor(AppointmentStatus s) {
  switch (s) {
    case AppointmentStatus.pending:
      return AppColors.warning;
    case AppointmentStatus.confirmed:
      return AppColors.primary;
    case AppointmentStatus.completed:
      return AppColors.success;
    case AppointmentStatus.cancelled:
      return AppColors.error;
  }
}

class AppointmentsTable extends StatelessWidget {
  const AppointmentsTable({
    super.key,
    required this.appointments,
    required this.onStatusChanged,
    required this.onDelete,
  });

  final List<Appointment> appointments;
  final void Function(Appointment, AppointmentStatus) onStatusChanged;
  final ValueChanged<Appointment> onDelete;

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
                Expanded(flex: 3, child: Text('Patient', style: _headerStyle)),
                Expanded(flex: 3, child: Text('Doctor', style: _headerStyle)),
                Expanded(flex: 3, child: Text('Date', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Price', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Status', style: _headerStyle)),
                SizedBox(width: 56),
              ],
            ),
          ),
          for (final a in appointments) ...[
            const Divider(height: 1, color: AppColors.border),
            _Row(
              appointment: a,
              onStatusChanged: (s) => onStatusChanged(a, s),
              onDelete: () => onDelete(a),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.appointment,
    required this.onStatusChanged,
    required this.onDelete,
  });

  final Appointment appointment;
  final ValueChanged<AppointmentStatus> onStatusChanged;
  final VoidCallback onDelete;

  String _two(int n) => n.toString().padLeft(2, '0');

  String _date(DateTime? d) => d == null
      ? '-'
      : '${d.day}/${d.month}/${d.year}  ${_two(d.hour)}:${_two(d.minute)}';

  String _price(double p) =>
      p == 0 ? '-' : '\$${p.toStringAsFixed(p % 1 == 0 ? 0 : 2)}';

  String _orDash(String v) => v.isEmpty ? '-' : v;

  @override
  Widget build(BuildContext context) {
    const secondary = TextStyle(color: AppColors.textSecondary);
    final color = statusColor(appointment.status);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm + 4,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              _orDash(appointment.patientName),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _orDash(appointment.doctorName),
              overflow: TextOverflow.ellipsis,
              style: secondary,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(_date(appointment.date), style: secondary),
          ),
          Expanded(
            flex: 2,
            child: Text(_price(appointment.price), style: secondary),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: PopupMenuButton<AppointmentStatus>(
                tooltip: 'Change status',
                onSelected: onStatusChanged,
                itemBuilder: (_) => [
                  for (final s in AppointmentStatus.values)
                    PopupMenuItem(value: s, child: Text(s.label)),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        appointment.status.label,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: color, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: IconButton(
              tooltip: 'Delete',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline,
                  color: AppColors.error, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
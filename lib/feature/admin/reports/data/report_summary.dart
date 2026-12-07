import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';

class ReportSummary {
  const ReportSummary({
    required this.total,
    required this.completed,
    required this.cancelled,
    required this.revenue,
    required this.labels,
    required this.values,
  });

  final int total;
  final int completed;
  final int cancelled;
  final double revenue;
  final List<String> labels;
  final List<double> values;

  factory ReportSummary.from(List<Appointment> all, int days) {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: days - 1));

    final bucketSize = days <= 30 ? 1 : 7;
    final bucketCount = (days / bucketSize).ceil();
    final counts = List<double>.filled(bucketCount, 0);

    var total = 0;
    var completed = 0;
    var cancelled = 0;
    var revenue = 0.0;

    for (final a in all) {
      final d = a.date;
      if (d == null) continue;

      final day = DateTime.utc(d.year, d.month, d.day);
      final offset = day.difference(start).inDays;
      if (offset < 0 || offset >= days) continue;

      total++;
      counts[offset ~/ bucketSize] += 1;

      if (a.status == AppointmentStatus.completed) {
        completed++;
        revenue += a.price;
      } else if (a.status == AppointmentStatus.cancelled) {
        cancelled++;
      }
    }

    final labels = [
      for (var i = 0; i < bucketCount; i++)
            () {
          final d = start.add(Duration(days: i * bucketSize));
          return '${d.day}/${d.month}';
        }(),
    ];

    return ReportSummary(
      total: total,
      completed: completed,
      cancelled: cancelled,
      revenue: revenue,
      labels: labels,
      values: counts,
    );
  }
}
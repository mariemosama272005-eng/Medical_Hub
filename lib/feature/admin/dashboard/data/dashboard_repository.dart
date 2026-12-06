import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';

class DepartmentCount {
  const DepartmentCount(this.name, this.patients);

  final String name;
  final int patients;
}

class DashboardStats {
  const DashboardStats({
    required this.patients,
    required this.doctors,
    required this.appointments,
    required this.revenue,
    required this.monthLabels,
    required this.monthValues,
    required this.departments,
  });

  final int patients;
  final int doctors;
  final int appointments;
  final double revenue;
  final List<String> monthLabels;
  final List<double> monthValues;
  final List<DepartmentCount> departments;
}

class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  Future<int> _count(Query<Map<String, dynamic>> query) async {
    final snapshot = await query.count().get();
    return snapshot.count ?? 0;
  }

  Future<DashboardStats> fetchStats() async {
    final counts = await Future.wait([
      _count(_db.collection('users').where('role', isEqualTo: 'patient')),
      _count(_db.collection('doctors')),
    ]);


    final snap = await _db.collection('appointments').get();
    final appointments = snap.docs.map(Appointment.fromDoc).toList();


    final revenue = appointments
        .where((a) => a.status == AppointmentStatus.completed)
        .fold<double>(0, (sum, a) => sum + a.price);

    // آخر 6 شهور (بما فيهم الشهر الحالي)
    final now = DateTime.now();
    final months = [
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    int key(DateTime d) => d.year * 12 + d.month;
    final perMonth = {for (final m in months) key(m): 0};
    for (final a in appointments) {
      final d = a.date;
      if (d == null) continue;
      final k = key(d);
      if (perMonth.containsKey(k)) perMonth[k] = perMonth[k]! + 1;
    }

    final byDepartment = <String, Set<String>>{};
    for (final a in appointments) {
      final dept = a.specialty.isEmpty ? 'Unspecified' : a.specialty;
      final patient = a.patientId.isNotEmpty ? a.patientId : a.patientName;
      if (patient.isEmpty) continue;
      byDepartment.putIfAbsent(dept, () => <String>{}).add(patient);
    }
    final departments = byDepartment.entries
        .map((e) => DepartmentCount(e.key, e.value.length))
        .toList()
      ..sort((a, b) => b.patients.compareTo(a.patients));

    return DashboardStats(
      patients: counts[0],
      doctors: counts[1],
      appointments: appointments.length,
      revenue: revenue,
      monthLabels: [for (final m in months) _monthNames[m.month - 1]],
      monthValues: [for (final m in months) perMonth[key(m)]!.toDouble()],
      departments: departments,
    );
  }
}
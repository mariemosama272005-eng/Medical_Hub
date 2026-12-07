import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  completed('Completed'),
  cancelled('Cancelled');

  const AppointmentStatus(this.label);
  final String label;

  static AppointmentStatus parse(String? value) {
    return AppointmentStatus.values.firstWhere(
          (s) => s.name == value,
      orElse: () => AppointmentStatus.pending,
    );
  }
}

class Appointment {
  const Appointment({
    required this.id,
    required this.patientName,
    required this.doctorName,
    this.patientId = '',
    this.specialty = '',
    this.date,
    this.createdAt,
    this.status = AppointmentStatus.pending,
    this.price = 0,
  });

  final String id;
  final String patientName;
  final String doctorName;
  final String patientId;
  final String specialty;
  final DateTime? date;
  final DateTime? createdAt;
  final AppointmentStatus status;
  final double price;

  factory Appointment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final rawDate = d['date'];
    final rawCreated = d['createdAt'];
    return Appointment(
      id: doc.id,
      patientName: (d['patientName'] ?? '') as String,
      doctorName: (d['doctorName'] ?? '') as String,
      patientId: (d['patientId'] ?? '') as String,
      specialty: (d['specialty'] ?? '') as String,
      date: rawDate is Timestamp ? rawDate.toDate() : null,
      createdAt: rawCreated is Timestamp ? rawCreated.toDate() : null,
      status: AppointmentStatus.parse(d['status'] as String?),
      price: ((d['price'] as num?) ?? 0).toDouble(),
    );
  }
}
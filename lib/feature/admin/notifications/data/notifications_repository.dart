import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointments_repository.dart';
import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';
import 'package:medical_hub/feature/admin/patients/data/patients_repository.dart';

class NotificationsRepository {
  NotificationsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final _appointments = AppointmentsRepository();
  final _patients = PatientsRepository();

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null ? null : _db.collection('users').doc(uid);
  }

  Stream<List<Appointment>> watchAppointments() =>
      _appointments.watchAppointments();

  Stream<List<Patient>> watchPatients() => _patients.watchPatients();

  Stream<DateTime?> watchSeenAt() {
    final doc = _userDoc;
    if (doc == null) return Stream.value(null);
    return doc.snapshots().map((snap) {
      final v = snap.data()?['notificationsSeenAt'];
      return v is Timestamp ? v.toDate() : null;
    });
  }

  Future<void> markSeen() {
    final doc = _userDoc;
    if (doc == null) return Future.value();
    return doc.set(
      {'notificationsSeenAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }
}
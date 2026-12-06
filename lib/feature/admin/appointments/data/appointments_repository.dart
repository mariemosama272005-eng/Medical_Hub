import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';

class AppointmentsRepository {
  AppointmentsRepository({FirebaseFirestore? firestore})
      : _col = (firestore ?? FirebaseFirestore.instance)
      .collection('appointments');

  final CollectionReference<Map<String, dynamic>> _col;

  /// الأحدث الأول، والترتيب هنا عشان ما نحتاجش index
  Stream<List<Appointment>> watchAppointments() {
    return _col.snapshots().map((snap) {
      final list = snap.docs.map(Appointment.fromDoc).toList();
      list.sort((a, b) {
        final da = a.date?.millisecondsSinceEpoch ?? 0;
        final db = b.date?.millisecondsSinceEpoch ?? 0;
        return db.compareTo(da);
      });
      return list;
    });
  }

  Future<void> updateStatus(String id, AppointmentStatus status) =>
      _col.doc(id).update({'status': status.name});

  Future<void> delete(String id) => _col.doc(id).delete();
}
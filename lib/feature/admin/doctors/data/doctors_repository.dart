import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medical_hub/feature/admin/doctors/data/doctor_model.dart';

class DoctorsRepository {
  DoctorsRepository({FirebaseFirestore? firestore})
      : _col = (firestore ?? FirebaseFirestore.instance).collection('doctors');

  final CollectionReference<Map<String, dynamic>> _col;

  /// بيتحدّث لوحده أول ما يحصل أي تغيير في Firestore
  Stream<List<Doctor>> watchDoctors() {
    return _col.snapshots().map((snap) {
      final list = snap.docs.map(Doctor.fromDoc).toList();
      list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return list;
    });
  }

  Future<void> add(Doctor doctor) => _col.add({
    ...doctor.toMap(),
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> update(Doctor doctor) =>
      _col.doc(doctor.id).update(doctor.toMap());

  Future<void> delete(String id) => _col.doc(id).delete();
}
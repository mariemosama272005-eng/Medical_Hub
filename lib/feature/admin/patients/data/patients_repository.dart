import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';

class PatientsRepository {
  PatientsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<Patient>> watchPatients() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'patient')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Patient.fromDoc).toList();
      list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return list;
    });
  }
}
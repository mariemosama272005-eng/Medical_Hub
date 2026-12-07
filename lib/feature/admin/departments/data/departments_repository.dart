import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medical_hub/feature/admin/departments/data/department_model.dart';

class DepartmentsRepository {
  DepartmentsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('departments');

  Stream<List<Department>> watchDepartments() {
    return _col.snapshots().map((snap) {
      final list = snap.docs.map(Department.fromDoc).toList();
      list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return list;
    });
  }

  /// عدد الدكاترة لكل تخصص (المفتاح اسم التخصص بحروف صغيرة)
  Stream<Map<String, int>> watchDoctorCounts() {
    return _db.collection('doctors').snapshots().map((snap) {
      final counts = <String, int>{};
      for (final doc in snap.docs) {
        final key =
        ((doc.data()['specialty'] ?? '') as String).trim().toLowerCase();
        if (key.isEmpty) continue;
        counts[key] = (counts[key] ?? 0) + 1;
      }
      return counts;
    });
  }

  Future<void> add(Department department) => _col.add({
    ...department.toMap(),
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> update(Department department) =>
      _col.doc(department.id).update(department.toMap());

  Future<void> delete(String id) => _col.doc(id).delete();
}
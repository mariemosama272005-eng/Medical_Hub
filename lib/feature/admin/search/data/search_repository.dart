import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';
import 'package:medical_hub/feature/admin/departments/data/department_model.dart';
import 'package:medical_hub/feature/admin/doctors/data/doctor_model.dart';
import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';

class SearchIndex {
  const SearchIndex({
    this.doctors = const [],
    this.patients = const [],
    this.departments = const [],
    this.appointments = const [],
  });

  final List<Doctor> doctors;
  final List<Patient> patients;
  final List<Department> departments;
  final List<Appointment> appointments;
}

class SearchRepository {
  SearchRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _limit = 500;

  Future<List<T>> _fetch<T>(
      Query<Map<String, dynamic>> query,
      T Function(QueryDocumentSnapshot<Map<String, dynamic>>) parse,
      String label,
      ) async {
    try {
      final snap = await query.limit(_limit).get();
      return snap.docs.map(parse).toList();
    } catch (e) {
      debugPrint('SEARCH ($label) ERROR: $e');
      return <T>[];
    }
  }

  Future<SearchIndex> load() async {
    final results = await Future.wait([
      _fetch<Doctor>(_db.collection('doctors'), Doctor.fromDoc, 'doctors'),
      _fetch<Patient>(
        _db.collection('users').where('role', isEqualTo: 'patient'),
        Patient.fromDoc,
        'patients',
      ),
      _fetch<Department>(
        _db.collection('departments'),
        Department.fromDoc,
        'departments',
      ),
      _fetch<Appointment>(
        _db.collection('appointments'),
        Appointment.fromDoc,
        'appointments',
      ),
    ]);

    return SearchIndex(
      doctors: results[0] as List<Doctor>,
      patients: results[1] as List<Patient>,
      departments: results[2] as List<Department>,
      appointments: results[3] as List<Appointment>,
    );
  }
}
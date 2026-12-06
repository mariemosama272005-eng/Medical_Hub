import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  const Patient({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final DateTime? createdAt;

  factory Patient.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final created = d['createdAt'];
    return Patient(
      id: doc.id,
      name: (d['name'] ?? '') as String,
      email: (d['email'] ?? '') as String,
      phone: (d['phone'] ?? '') as String,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
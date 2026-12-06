import 'package:cloud_firestore/cloud_firestore.dart';

class Doctor {
  const Doctor({
    this.id = '',
    required this.name,
    required this.specialty,
    this.email = '',
    this.phone = '',
    this.isActive = true,
  });

  final String id;
  final String name;
  final String specialty;
  final String email;
  final String phone;
  final bool isActive;

  factory Doctor.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Doctor(
      id: doc.id,
      name: (d['name'] ?? '') as String,
      specialty: (d['specialty'] ?? '') as String,
      email: (d['email'] ?? '') as String,
      phone: (d['phone'] ?? '') as String,
      isActive: (d['isActive'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'specialty': specialty,
    'email': email,
    'phone': phone,
    'isActive': isActive,
  };
}
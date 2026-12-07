import 'package:cloud_firestore/cloud_firestore.dart';

class Department {
  const Department({
    this.id = '',
    required this.name,
    this.description = '',
  });

  final String id;
  final String name;
  final String description;

  factory Department.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Department(
      id: doc.id,
      name: (d['name'] ?? '') as String,
      description: (d['description'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
  };
}
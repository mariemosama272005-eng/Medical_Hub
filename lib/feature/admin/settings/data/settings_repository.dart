import 'package:cloud_firestore/cloud_firestore.dart';

class ClinicSettings {
  const ClinicSettings({
    this.name = '',
    this.phone = '',
    this.address = '',
    this.workingHours = '',
  });

  final String name;
  final String phone;
  final String address;
  final String workingHours;

  factory ClinicSettings.fromMap(Map<String, dynamic>? d) {
    final m = d ?? {};
    return ClinicSettings(
      name: (m['name'] ?? '') as String,
      phone: (m['phone'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      workingHours: (m['workingHours'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'address': address,
    'workingHours': workingHours,
  };
}

class SettingsRepository {
  SettingsRepository({FirebaseFirestore? firestore})
      : _doc = (firestore ?? FirebaseFirestore.instance)
      .collection('settings')
      .doc('clinic');

  final DocumentReference<Map<String, dynamic>> _doc;

  Future<ClinicSettings> fetch() async {
    final snap = await _doc.get();
    return ClinicSettings.fromMap(snap.data());
  }

  Future<void> save(ClinicSettings s) =>
      _doc.set(s.toMap(), SetOptions(merge: true));
}
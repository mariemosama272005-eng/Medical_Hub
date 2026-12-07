import 'package:flutter/material.dart';
import 'package:medical_hub/core/routes/app_routes.dart';
import 'package:medical_hub/feature/admin/search/data/search_repository.dart';

class SearchHit {
  const SearchHit({
    required this.group,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final String group;
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
}

String _date(DateTime? d) => d == null ? '-' : '${d.day}/${d.month}/${d.year}';

List<SearchHit> runSearch(
    SearchIndex index,
    String rawQuery, {
      int perGroup = 5,
    }) {
  final q = rawQuery.trim().toLowerCase();
  if (q.isEmpty) return const [];

  bool match(List<String> fields) =>
      fields.any((f) => f.toLowerCase().contains(q));

  final doctors = index.doctors
      .where((d) => match([d.name, d.specialty, d.email]))
      .take(perGroup)
      .map(
        (d) => SearchHit(
      group: 'Doctors',
      title: d.name.isEmpty ? 'Unnamed doctor' : d.name,
      subtitle: d.specialty.isEmpty ? 'Doctor' : d.specialty,
      icon: Icons.medical_services_outlined,
      route: AppRoutes.doctors,
    ),
  );

  final patients = index.patients
      .where((p) => match([p.name, p.email, p.phone]))
      .take(perGroup)
      .map(
        (p) => SearchHit(
      group: 'Patients',
      title: p.name.isNotEmpty
          ? p.name
          : (p.email.isNotEmpty ? p.email : 'Unnamed patient'),
      subtitle: p.email.isNotEmpty
          ? p.email
          : (p.phone.isNotEmpty ? p.phone : 'Patient'),
      icon: Icons.people_outline,
      route: AppRoutes.patients,
    ),
  );

  final departments = index.departments
      .where((d) => match([d.name, d.description]))
      .take(perGroup)
      .map(
        (d) => SearchHit(
      group: 'Departments',
      title: d.name.isEmpty ? 'Unnamed department' : d.name,
      subtitle: d.description.isEmpty ? 'Department' : d.description,
      icon: Icons.apartment_outlined,
      route: AppRoutes.departments,
    ),
  );

  final appointments = index.appointments
      .where((a) => match([a.patientName, a.doctorName]))
      .take(perGroup)
      .map(
        (a) => SearchHit(
      group: 'Appointments',
      title: a.patientName.isEmpty ? 'Unknown patient' : a.patientName,
      subtitle:
      '${a.doctorName.isEmpty ? 'Unknown doctor' : a.doctorName}'
          ' · ${_date(a.date)} · ${a.status.label}',
      icon: Icons.calendar_month_outlined,
      route: AppRoutes.appointments,
    ),
  );

  return [...doctors, ...patients, ...departments, ...appointments];
}
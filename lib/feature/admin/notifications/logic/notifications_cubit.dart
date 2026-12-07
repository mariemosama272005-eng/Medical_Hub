import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/routes/app_routes.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';
import 'package:medical_hub/feature/admin/notifications/data/notification_item.dart';
import 'package:medical_hub/feature/admin/notifications/data/notifications_repository.dart';
import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';

class NotificationsState {
  const NotificationsState({this.items = const [], this.seenAt});

  final List<NotificationItem> items;
  final DateTime? seenAt;

  bool isUnread(NotificationItem item) =>
      seenAt == null || item.time.isAfter(seenAt!);

  int get unreadCount => items.where(isUnread).length;
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo) : super(const NotificationsState()) {
    _subs.addAll([
      _repo.watchAppointments().listen(
            (list) {
          _appointments = list;
          _publish();
        },
        onError: (Object e) => debugPrint('NOTIFICATIONS (appointments): $e'),
      ),
      _repo.watchPatients().listen(
            (list) {
          _patients = list;
          _publish();
        },
        onError: (Object e) => debugPrint('NOTIFICATIONS (patients): $e'),
      ),
      _repo.watchSeenAt().listen(
            (seenAt) {
          if (seenAt != null) _seenAt = seenAt;
          _seenLoaded = true;
          _publish();
        },
        onError: (Object e) {
          debugPrint('NOTIFICATIONS (seenAt): $e');
          _seenLoaded = true;
          _publish();
        },
      ),
    ]);
  }

  static const _maxItems = 20;

  final NotificationsRepository _repo;
  final _subs = <StreamSubscription<dynamic>>[];

  List<Appointment> _appointments = const [];
  List<Patient> _patients = const [];
  DateTime? _seenAt;
  bool _seenLoaded = false;

  void _publish() {
    if (!_seenLoaded) return;

    final items = <NotificationItem>[];

    for (final a in _appointments) {
      if (a.status != AppointmentStatus.pending) continue;
      final time = a.createdAt ?? a.date;
      if (time == null) continue;

      final patient = a.patientName.isEmpty ? 'A patient' : a.patientName;
      final doctor = a.doctorName.isEmpty ? '' : ' with ${a.doctorName}';
      items.add(
        NotificationItem(
          id: 'appointment-${a.id}',
          title: 'New appointment request',
          subtitle: '$patient$doctor',
          time: time,
          icon: Icons.calendar_month_outlined,
          route: AppRoutes.appointments,
        ),
      );
    }

    for (final p in _patients) {
      final time = p.createdAt;
      if (time == null) continue;

      final who = p.name.isNotEmpty
          ? p.name
          : (p.email.isNotEmpty ? p.email : 'A new patient');
      items.add(
        NotificationItem(
          id: 'patient-${p.id}',
          title: 'New patient registered',
          subtitle: who,
          time: time,
          icon: Icons.person_add_alt_outlined,
          route: AppRoutes.patients,
        ),
      );
    }

    items.sort((a, b) => b.time.compareTo(a.time));

    emit(
      NotificationsState(
        items: items.take(_maxItems).toList(),
        seenAt: _seenAt,
      ),
    );
  }

  Future<void> markAllSeen() async {
    if (state.unreadCount == 0) return;

    _seenAt = DateTime.now();
    _publish();

    try {
      await _repo.markSeen();
    } catch (e) {
      debugPrint('MARK SEEN ERROR: $e');
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
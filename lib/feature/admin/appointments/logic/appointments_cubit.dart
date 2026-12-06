import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointments_repository.dart';
import 'package:medical_hub/feature/admin/appointments/logic/appointments_state.dart';

class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit(this._repo) : super(const AppointmentsLoading()) {
    _sub = _repo.watchAppointments().listen(
          (list) => emit(AppointmentsLoaded(list)),
      onError: (Object e) {
        debugPrint('APPOINTMENTS ERROR: $e');
        emit(const AppointmentsError('Could not load appointments.'));
      },
    );
  }

  final AppointmentsRepository _repo;
  late final StreamSubscription<List<Appointment>> _sub;

  Future<void> updateStatus(String id, AppointmentStatus status) =>
      _repo.updateStatus(id, status);

  Future<void> delete(String id) => _repo.delete(id);

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';
import 'package:medical_hub/feature/admin/appointments/data/appointments_repository.dart';
import 'package:medical_hub/feature/admin/reports/logic/reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(AppointmentsRepository repo) : super(const ReportsLoading()) {
    _sub = repo.watchAppointments().listen(
          (list) {
        _all = list;
        _publish();
      },
      onError: (Object e) {
        debugPrint('REPORTS ERROR: $e');
        emit(const ReportsError('Could not load reports.'));
      },
    );
  }

  late final StreamSubscription<List<Appointment>> _sub;
  List<Appointment>? _all;
  int _days = 30;

  void _publish() {
    final all = _all;
    if (all == null) return;
    emit(ReportsLoaded(all, _days));
  }

  void setRange(int days) {
    _days = days;
    _publish();
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
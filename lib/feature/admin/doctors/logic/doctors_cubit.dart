import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/doctors/data/doctor_model.dart';
import 'package:medical_hub/feature/admin/doctors/data/doctors_repository.dart';
import 'package:medical_hub/feature/admin/doctors/logic/doctors_state.dart';

class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit(this._repo) : super(const DoctorsLoading()) {
    _sub = _repo.watchDoctors().listen(
          (list) => emit(DoctorsLoaded(list)),
      onError: (Object e) {
        debugPrint('DOCTORS ERROR: $e');
        emit(const DoctorsError('Could not load doctors.'));
      },
    );
  }

  final DoctorsRepository _repo;
  late final StreamSubscription<List<Doctor>> _sub;

  Future<void> add(Doctor doctor) => _repo.add(doctor);
  Future<void> update(Doctor doctor) => _repo.update(doctor);
  Future<void> delete(String id) => _repo.delete(id);

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
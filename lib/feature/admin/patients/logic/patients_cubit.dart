import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';
import 'package:medical_hub/feature/admin/patients/data/patients_repository.dart';
import 'package:medical_hub/feature/admin/patients/logic/patients_state.dart';

class PatientsCubit extends Cubit<PatientsState> {
  PatientsCubit(PatientsRepository repo) : super(const PatientsLoading()) {
    _sub = repo.watchPatients().listen(
          (list) => emit(PatientsLoaded(list)),
      onError: (Object e) {
        debugPrint('PATIENTS ERROR: $e');
        emit(const PatientsError('Could not load patients.'));
      },
    );
  }

  late final StreamSubscription<List<Patient>> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
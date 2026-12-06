import 'package:medical_hub/feature/admin/patients/data/patient_model.dart';

sealed class PatientsState {
  const PatientsState();
}

class PatientsLoading extends PatientsState {
  const PatientsLoading();
}

class PatientsLoaded extends PatientsState {
  const PatientsLoaded(this.patients);
  final List<Patient> patients;
}

class PatientsError extends PatientsState {
  const PatientsError(this.message);
  final String message;
}
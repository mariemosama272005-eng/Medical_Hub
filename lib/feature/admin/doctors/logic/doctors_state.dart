import 'package:medical_hub/feature/admin/doctors/data/doctor_model.dart';

sealed class DoctorsState {
  const DoctorsState();
}

class DoctorsLoading extends DoctorsState {
  const DoctorsLoading();
}

class DoctorsLoaded extends DoctorsState {
  const DoctorsLoaded(this.doctors);
  final List<Doctor> doctors;
}

class DoctorsError extends DoctorsState {
  const DoctorsError(this.message);
  final String message;
}
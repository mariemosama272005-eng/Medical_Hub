import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';

sealed class AppointmentsState {
  const AppointmentsState();
}

class AppointmentsLoading extends AppointmentsState {
  const AppointmentsLoading();
}

class AppointmentsLoaded extends AppointmentsState {
  const AppointmentsLoaded(this.appointments);
  final List<Appointment> appointments;
}

class AppointmentsError extends AppointmentsState {
  const AppointmentsError(this.message);
  final String message;
}
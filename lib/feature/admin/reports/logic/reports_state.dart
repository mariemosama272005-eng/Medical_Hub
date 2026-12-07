import 'package:medical_hub/feature/admin/appointments/data/appointment_model.dart';

sealed class ReportsState {
  const ReportsState();
}

class ReportsLoading extends ReportsState {
  const ReportsLoading();
}

class ReportsLoaded extends ReportsState {
  const ReportsLoaded(this.appointments, this.days);

  final List<Appointment> appointments;
  final int days;
}

class ReportsError extends ReportsState {
  const ReportsError(this.message);
  final String message;
}
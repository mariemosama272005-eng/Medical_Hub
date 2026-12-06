import 'package:medical_hub/feature/admin/dashboard/data/dashboard_repository.dart';

sealed class DashboardState {
  const DashboardState();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.stats);
  final DashboardStats stats;
}

class DashboardError extends DashboardState {
  const DashboardError(this.message);
  final String message;
}
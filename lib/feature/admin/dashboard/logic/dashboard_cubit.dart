import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/dashboard/data/dashboard_repository.dart';
import 'package:medical_hub/feature/admin/dashboard/logic/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repo) : super(const DashboardLoading());

  final DashboardRepository _repo;

  Future<void> load() async {
    emit(const DashboardLoading());
    try {
      emit(DashboardLoaded(await _repo.fetchStats()));
    } catch (e) {
      debugPrint('DASHBOARD ERROR: $e');
      emit(const DashboardError('Could not load dashboard data.'));
    }
  }
}
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/departments/data/department_model.dart';
import 'package:medical_hub/feature/admin/departments/data/departments_repository.dart';
import 'package:medical_hub/feature/admin/departments/logic/departments_state.dart';

class DepartmentsCubit extends Cubit<DepartmentsState> {
  DepartmentsCubit(this._repo) : super(const DepartmentsLoading()) {
    _deptSub = _repo.watchDepartments().listen(
          (list) {
        _departments = list;
        _publish();
      },
      onError: (Object e) {
        debugPrint('DEPARTMENTS ERROR: $e');
        emit(const DepartmentsError('Could not load departments.'));
      },
    );

    _countSub = _repo.watchDoctorCounts().listen(
          (counts) {
        _counts = counts;
        _publish();
      },
      onError: (Object e) => debugPrint('DOCTOR COUNTS ERROR: $e'),
    );
  }

  final DepartmentsRepository _repo;
  late final StreamSubscription<List<Department>> _deptSub;
  late final StreamSubscription<Map<String, int>> _countSub;

  List<Department>? _departments;
  Map<String, int> _counts = const {};

  void _publish() {
    final departments = _departments;
    if (departments == null) return;
    emit(DepartmentsLoaded(departments, _counts));
  }

  Future<void> add(Department department) => _repo.add(department);
  Future<void> update(Department department) => _repo.update(department);
  Future<void> delete(String id) => _repo.delete(id);

  @override
  Future<void> close() {
    _deptSub.cancel();
    _countSub.cancel();
    return super.close();
  }
}
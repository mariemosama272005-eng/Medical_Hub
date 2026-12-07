import 'package:medical_hub/feature/admin/departments/data/department_model.dart';

sealed class DepartmentsState {
  const DepartmentsState();
}

class DepartmentsLoading extends DepartmentsState {
  const DepartmentsLoading();
}

class DepartmentsLoaded extends DepartmentsState {
  const DepartmentsLoaded(this.departments, this.doctorCounts);

  final List<Department> departments;

  final Map<String, int> doctorCounts;

  int doctorsIn(Department d) =>
      doctorCounts[d.name.trim().toLowerCase()] ?? 0;
}

class DepartmentsError extends DepartmentsState {
  const DepartmentsError(this.message);
  final String message;
}
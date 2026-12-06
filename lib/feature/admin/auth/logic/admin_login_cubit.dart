import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/auth/data/admin_auth_repository.dart';
import 'package:medical_hub/feature/admin/auth/logic/admin_login_state.dart';

class AdminLoginCubit extends Cubit<AdminLoginState> {
  AdminLoginCubit(this._repo) : super(const AdminLoginInitial());

  final AdminAuthRepository _repo;

  Future<void> login(String email, String password) async {
    if (state is AdminLoginLoading) return;
    emit(const AdminLoginLoading(method: AdminAuthMethod.email));
    try {
      await _repo.login(email, password);
      emit(const AdminLoginSuccess());
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');
      emit(AdminLoginFailure(e is String ? e : 'Something went wrong.'));
    }
  }

  Future<void> loginWithGoogle() async {
    if (state is AdminLoginLoading) return;
    emit(const AdminLoginLoading(method: AdminAuthMethod.google));
    try {
      await _repo.loginWithGoogle();
      emit(const AdminLoginSuccess());
    } catch (e) {
      debugPrint('GOOGLE LOGIN ERROR: $e');
      emit(AdminLoginFailure(e is String ? e : 'Google sign-in failed.'));
    }
  }

  Future<void> loginWithApple() async {
    if (state is AdminLoginLoading) return;
    emit(const AdminLoginLoading(method: AdminAuthMethod.apple));
    try {
      await _repo.loginWithApple();
      emit(const AdminLoginSuccess());
    } catch (e) {
      debugPrint('APPLE LOGIN ERROR: $e');
      emit(AdminLoginFailure(e is String ? e : 'Apple sign-in failed.'));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    await _repo.sendPasswordResetEmail(email);
  }

  void clearError() {
    if (state is AdminLoginFailure) {
      emit(const AdminLoginInitial());
    }
  }
}

enum AdminAuthMethod {
  email,
  google,
  apple,
}

sealed class AdminLoginState {
  const AdminLoginState();
}

class AdminLoginInitial extends AdminLoginState {
  const AdminLoginInitial();
}

class AdminLoginLoading extends AdminLoginState {
  const AdminLoginLoading({this.method = AdminAuthMethod.email});
  final AdminAuthMethod method;
}

class AdminLoginSuccess extends AdminLoginState {
  const AdminLoginSuccess();
}

class AdminLoginFailure extends AdminLoginState {
  const AdminLoginFailure(this.message);
  final String message;
}

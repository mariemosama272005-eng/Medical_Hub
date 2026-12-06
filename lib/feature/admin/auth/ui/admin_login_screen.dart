import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:medical_hub/core/routes/app_routes.dart';
import 'package:medical_hub/feature/admin/auth/data/admin_auth_repository.dart';
import 'package:medical_hub/feature/admin/auth/logic/admin_login_cubit.dart';
import 'package:medical_hub/feature/admin/auth/logic/admin_login_state.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/login_form.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/login_header.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/login_palette.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/social_login_buttons.dart';

class AdminLoginScreen extends StatelessWidget {
  const AdminLoginScreen({super.key, this.repository});

  final AdminAuthRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminLoginCubit(repository ?? AdminAuthRepository()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  String? _resetSuccessMessage;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitEmailLogin() {
    FocusScope.of(context).unfocus();
    setState(() => _resetSuccessMessage = null);
    if (_formKey.currentState!.validate()) {
      context.read<AdminLoginCubit>().login(
            _emailController.text,
            _passwordController.text,
          );
    }
  }

  void _submitGoogleLogin() {
    FocusScope.of(context).unfocus();
    setState(() => _resetSuccessMessage = null);
    context.read<AdminLoginCubit>().loginWithGoogle();
  }

  void _submitAppleLogin() {
    FocusScope.of(context).unfocus();
    setState(() => _resetSuccessMessage = null);
    context.read<AdminLoginCubit>().loginWithApple();
  }

  Future<void> _openForgotPasswordDialog() async {
    final cubit = context.read<AdminLoginCubit>();
    cubit.clearError();
    setState(() => _resetSuccessMessage = null);

    final sentEmail = await showDialog<String>(
      context: context,
      builder: (_) => ForgotPasswordDialog(
        initialEmail: _emailController.text,
        onSendReset: cubit.sendPasswordReset,
      ),
    );

    if (sentEmail != null && mounted) {
      setState(() {
        _resetSuccessMessage =
            'Password reset email sent to $sentEmail. Please check your inbox.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 480;
    final outerPadding = isCompact ? 16.0 : 28.0;
    final cardPadding = isCompact ? 24.0 : 36.0;

    return Scaffold(
      backgroundColor: LoginPalette.background,
      body: Stack(
        children: [
          const _AmbientMedicalBackground(),
          SafeArea(
            child: BlocConsumer<AdminLoginCubit, AdminLoginState>(
              listener: (context, state) {
                if (state is AdminLoginSuccess) {
                  context.go(AppRoutes.dashboard);
                }
              },
              builder: (context, state) {
                final isBusy = state is AdminLoginLoading;
                final activeMethod =
                    state is AdminLoginLoading ? state.method : null;
                final errorMessage =
                    state is AdminLoginFailure ? state.message : null;

                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: outerPadding,
                      vertical: 28,
                    ),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(cardPadding),
                                decoration: BoxDecoration(
                                  color: LoginPalette.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: LoginPalette.border,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: LoginPalette.darkNavy
                                          .withValues(alpha: 0.06),
                                      blurRadius: 32,
                                      offset: const Offset(0, 14),
                                    ),
                                    BoxShadow(
                                      color: LoginPalette.primaryBlue
                                          .withValues(alpha: 0.04),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const LoginHeader(),
                                    const SizedBox(height: 28),
                                    AnimatedSize(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeOut,
                                      child: Column(
                                        children: [
                                          if (errorMessage != null) ...[
                                            _StatusBanner(
                                              message: errorMessage,
                                              isError: true,
                                              onDismiss: () => context
                                                  .read<AdminLoginCubit>()
                                                  .clearError(),
                                            ),
                                            const SizedBox(height: 18),
                                          ] else if (_resetSuccessMessage !=
                                              null) ...[
                                            _StatusBanner(
                                              message: _resetSuccessMessage!,
                                              isError: false,
                                              onDismiss: () => setState(
                                                () =>
                                                    _resetSuccessMessage = null,
                                              ),
                                            ),
                                            const SizedBox(height: 18),
                                          ],
                                        ],
                                      ),
                                    ),
                                    LoginForm(
                                      formKey: _formKey,
                                      emailController: _emailController,
                                      passwordController: _passwordController,
                                      isBusy: isBusy,
                                      isEmailLoading: activeMethod ==
                                          AdminAuthMethod.email,
                                      onSubmit: _submitEmailLogin,
                                      onForgotPassword:
                                          _openForgotPasswordDialog,
                                      onFieldChanged: () {
                                        if (errorMessage != null) {
                                          context
                                              .read<AdminLoginCubit>()
                                              .clearError();
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 22),
                                    SocialLoginButtons(
                                      isBusy: isBusy,
                                      isGoogleLoading: activeMethod ==
                                          AdminAuthMethod.google,
                                      isAppleLoading: activeMethod ==
                                          AdminAuthMethod.apple,
                                      onGooglePressed: _submitGoogleLogin,
                                      onApplePressed: _submitAppleLogin,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_user_outlined,
                                    size: 14,
                                    color: LoginPalette.textSubtle,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'Secured with Firebase Authentication • Admin Access Only',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: LoginPalette.textSubtle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientMedicalBackground extends StatelessWidget {
  const _AmbientMedicalBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -140,
            right: -110,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    LoginPalette.medicalTeal.withValues(alpha: 0.12),
                    LoginPalette.medicalTeal.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -160,
            left: -120,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    LoginPalette.primaryBlue.withValues(alpha: 0.10),
                    LoginPalette.primaryBlue.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final bg = isError ? LoginPalette.errorBg : LoginPalette.successBg;
    final border =
        isError ? LoginPalette.errorBorder : LoginPalette.successBorder;
    final fg = isError ? LoginPalette.error : LoginPalette.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              size: 18,
              color: fg,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onDismiss,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(Icons.close_rounded, size: 16, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/core/widgets/primary_button.dart';
import 'package:medical_hub/feature/admin/settings/data/settings_repository.dart';
import 'package:medical_hub/feature/admin/settings/logic/settings_cubit.dart';
import 'package:medical_hub/feature/admin/settings/logic/settings_state.dart';

import '../../../../core/widgets/ app_text_field.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsCubit(SettingsRepository()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionTitle('Settings'),
              const SizedBox(height: AppSpacing.lg),
              const _AccountCard(),
              const SizedBox(height: AppSpacing.lg),
              BlocBuilder<SettingsCubit, SettingsState>(
                builder: (context, state) {
                  if (state is SettingsLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (state is SettingsError) {
                    return _CardShell(
                      child: Column(
                        children: [
                          Text(
                            state.message,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<SettingsCubit>().load(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  return _ClinicForm(
                    settings: (state as SettingsLoaded).settings,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.navy,
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

void _toast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.error : AppColors.success,
    ),
  );
}

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  Future<void> _sendReset(BuildContext context, String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (context.mounted) _toast(context, 'Reset email sent to $email');
    } catch (e) {
      debugPrint('RESET PASSWORD ERROR: $e');
      if (context.mounted) {
        _toast(context, 'Could not send the email.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary,
                child: Text(
                  email.isEmpty ? 'A' : email[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      email,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text(
                      'Administrator',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: email.isEmpty ? null : () => _sendReset(context, email),
            icon: const Icon(Icons.lock_reset),
            label: const Text('Send password reset email'),
          ),
        ],
      ),
    );
  }
}

class _ClinicForm extends StatefulWidget {
  const _ClinicForm({required this.settings});

  final ClinicSettings settings;

  @override
  State<_ClinicForm> createState() => _ClinicFormState();
}

class _ClinicFormState extends State<_ClinicForm> {
  late final _name = TextEditingController(text: widget.settings.name);
  late final _phone = TextEditingController(text: widget.settings.phone);
  late final _address = TextEditingController(text: widget.settings.address);
  late final _hours =
  TextEditingController(text: widget.settings.workingHours);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _hours.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cubit = context.read<SettingsCubit>();
    setState(() => _saving = true);
    try {
      await cubit.save(
        ClinicSettings(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          workingHours: _hours.text.trim(),
        ),
      );
      if (mounted) _toast(context, 'Settings saved');
    } catch (e) {
      debugPrint('SAVE SETTINGS ERROR: $e');
      if (mounted) _toast(context, 'Could not save settings.', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Clinic Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _name,
            hint: 'Clinic name',
            prefixIcon: Icons.local_hospital_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _phone,
            hint: 'Phone',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _address,
            hint: 'Address',
            prefixIcon: Icons.location_on_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _hours,
            hint: 'Working hours (e.g. Sat-Thu 9 AM - 5 PM)',
            prefixIcon: Icons.schedule_outlined,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 200,
              child: PrimaryButton(
                text: 'Save Changes',
                isLoading: _saving,
                onPressed: _save,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
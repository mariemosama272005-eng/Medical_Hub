import 'package:medical_hub/feature/admin/settings/data/settings_repository.dart';

sealed class SettingsState {
  const SettingsState();
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsLoaded extends SettingsState {
  const SettingsLoaded(this.settings);
  final ClinicSettings settings;
}

class SettingsError extends SettingsState {
  const SettingsError(this.message);
  final String message;
}
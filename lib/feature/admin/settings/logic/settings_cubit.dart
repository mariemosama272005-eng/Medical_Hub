import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_hub/feature/admin/settings/data/settings_repository.dart';
import 'package:medical_hub/feature/admin/settings/logic/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repo) : super(const SettingsLoading()) {
    load();
  }

  final SettingsRepository _repo;

  Future<void> load() async {
    emit(const SettingsLoading());
    try {
      final settings = await _repo.fetch();
      if (!isClosed) emit(SettingsLoaded(settings));
    } catch (e) {
      debugPrint('SETTINGS ERROR: $e');
      if (!isClosed) emit(const SettingsError('Could not load settings.'));
    }
  }

  Future<void> save(ClinicSettings settings) async {
    await _repo.save(settings);
    if (!isClosed) emit(SettingsLoaded(settings));
  }
}
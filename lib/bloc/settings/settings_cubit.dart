import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  // Начальное состояние сразу собирается из сохранённых настроек.
  SettingsCubit(this._repository)
    : super(
        SettingsState(
          locale: Locale(_repository.loadLanguageCode()),
          themeMode: _repository.loadThemeMode(),
          remindersEnabled: _repository.loadRemindersEnabled(),
        ),
      );

  final SettingsRepository _repository;

  Future<void> changeLanguage(String languageCode) async {
    // Сначала обновляем экран, потом пишем на диск: интерфейс не ждёт записи.
    emit(state.copyWith(locale: Locale(languageCode)));
    await _repository.saveLanguageCode(languageCode);
  }

  Future<void> changeThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _repository.saveThemeMode(mode);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    emit(state.copyWith(remindersEnabled: enabled));
    await _repository.saveRemindersEnabled(enabled);
  }
}

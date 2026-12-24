import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Единственное место, которое знает, под какими ключами лежат настройки.
class SettingsRepository {
  const SettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _languageKey = 'language_code';
  static const _themeKey = 'theme_mode';
  static const _remindersKey = 'reminders_enabled';
  static const _showDoneKey = 'show_done_tasks';
  static const _defaultLanguage = 'ru';

  String loadLanguageCode() =>
      _preferences.getString(_languageKey) ?? _defaultLanguage;

  Future<void> saveLanguageCode(String code) =>
      _preferences.setString(_languageKey, code);

  ThemeMode loadThemeMode() {
    final savedName = _preferences.getString(_themeKey);
    // Если ничего не сохранено, берём тему телефона.
    return ThemeMode.values.asNameMap()[savedName] ?? ThemeMode.system;
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _preferences.setString(_themeKey, mode.name);

  bool loadRemindersEnabled() => _preferences.getBool(_remindersKey) ?? true;

  Future<void> saveRemindersEnabled(bool enabled) =>
      _preferences.setBool(_remindersKey, enabled);

  bool loadShowDone() => _preferences.getBool(_showDoneKey) ?? false;

  Future<void> saveShowDone(bool show) =>
      _preferences.setBool(_showDoneKey, show);
}

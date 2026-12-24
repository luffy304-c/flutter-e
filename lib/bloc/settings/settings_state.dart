import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Состояние неизменяемое: вместо правки полей создаём копию через copyWith.
/// Equatable сравнивает состояния по значениям, поэтому UI не перестраивается,
/// если пользователь ещё раз выбрал то же самое.
class SettingsState extends Equatable {
  const SettingsState({
    required this.locale,
    required this.themeMode,
    required this.remindersEnabled,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool remindersEnabled;

  SettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? remindersEnabled,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  @override
  List<Object?> get props => [locale, themeMode, remindersEnabled];
}

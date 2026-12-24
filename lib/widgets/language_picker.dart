import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/settings/settings_cubit.dart';

/// Выбор языка: на экране входа и в профиле.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, this.isShort = false});

  /// Короткие подписи (ҚАЗ, РУС, ENG) для экрана входа.
  final bool isShort;

  // Языки не переводим: каждый узнаёт свой.
  static const _names = {
    'kk': ('ҚАЗ', 'Қазақша'),
    'ru': ('РУС', 'Русский'),
    'en': ('ENG', 'English'),
  };

  @override
  Widget build(BuildContext context) {
    final selected = context.select(
      (SettingsCubit cubit) => cubit.state.locale.languageCode,
    );

    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        for (final MapEntry(key: code, value: (short, full)) in _names.entries)
          ButtonSegment(value: code, label: Text(isShort ? short : full)),
      ],
      selected: {selected},
      onSelectionChanged: (selection) {
        context.read<SettingsCubit>().changeLanguage(selection.first);
      },
    );
  }
}

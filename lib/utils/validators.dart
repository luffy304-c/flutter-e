import '../l10n/app_localizations.dart';

/// Проверки полей. Возвращают текст ошибки или null, если всё в порядке.
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static const minPasswordLength = 6;

  static String? required(String? value, AppLocalizations l10n) {
    return (value ?? '').trim().isEmpty ? l10n.validationRequired : null;
  }

  static String? email(String? value, AppLocalizations l10n) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return l10n.validationRequired;
    return _email.hasMatch(text) ? null : l10n.errorInvalidEmail;
  }

  static String? password(String? value, AppLocalizations l10n) {
    final text = value ?? '';
    if (text.isEmpty) return l10n.validationRequired;
    return text.length < minPasswordLength ? l10n.errorWeakPassword : null;
  }

  static String? repeatPassword(
    String? value,
    String password,
    AppLocalizations l10n,
  ) {
    return value == password ? null : l10n.validationPasswordsDiffer;
  }
}

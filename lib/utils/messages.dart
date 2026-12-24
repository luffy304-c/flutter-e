import 'package:flutter/material.dart';

/// Короткое сообщение внизу экрана. Новое сразу заменяет предыдущее.
void showMessage(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        persist: false,
        duration: const Duration(seconds: 4),
      ),
    );
}

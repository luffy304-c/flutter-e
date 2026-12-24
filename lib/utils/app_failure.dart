import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';

import '../l10n/app_localizations.dart';

/// Все ошибки, о которых приложение умеет рассказать пользователю.
enum AppFailure {
  network,
  invalidCredentials,
  emailInUse,
  invalidEmail,
  weakPassword,
  tooManyRequests,
  permissionDenied,
  server,
  unknown;

  /// Единственное место, где ошибки библиотек превращаются в наши.
  factory AppFailure.from(Object error) {
    if (error is DioException) {
      return error.response == null ? network : server;
    }
    if (error is SocketException) return network;
    if (error is FirebaseException) return _fromFirebaseCode(error.code);
    return unknown;
  }

  static AppFailure _fromFirebaseCode(String code) {
    return switch (code) {
      'network-request-failed' || 'unavailable' => network,
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'user-disabled' => invalidCredentials,
      'email-already-in-use' => emailInUse,
      'invalid-email' => invalidEmail,
      'weak-password' => weakPassword,
      'too-many-requests' => tooManyRequests,
      'permission-denied' => permissionDenied,
      _ => unknown,
    };
  }

  String message(AppLocalizations l10n) {
    return switch (this) {
      network => l10n.errorNetwork,
      invalidCredentials => l10n.errorCredentials,
      emailInUse => l10n.errorEmailInUse,
      invalidEmail => l10n.errorInvalidEmail,
      weakPassword => l10n.errorWeakPassword,
      tooManyRequests => l10n.errorTooManyRequests,
      permissionDenied => l10n.errorPermission,
      server => l10n.errorServer,
      unknown => l10n.errorUnknown,
    };
  }
}

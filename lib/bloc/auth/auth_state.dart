import 'package:equatable/equatable.dart';

import '../../repositories/auth_repository.dart';
import '../../utils/app_failure.dart';

/// unknown — сессия ещё проверяется, показываем заставку.
enum AuthStatus { unknown, signedOut, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isBusy = false,
    this.failure,
  });

  final AuthStatus status;
  final AppUser? user;

  /// Идёт запрос: кнопки заблокированы, на главной крутится индикатор.
  final bool isBusy;
  final AppFailure? failure;

  /// Ошибка не переносится в следующее состояние, её передают явно.
  AuthState copyWith({bool? isBusy, AppFailure? failure}) {
    return AuthState(
      status: status,
      user: user,
      isBusy: isBusy ?? this.isBusy,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, user, isBusy, failure];
}

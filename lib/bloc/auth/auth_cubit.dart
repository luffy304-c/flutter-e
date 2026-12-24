import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/user_profile.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/profile_repository.dart';
import '../../services/notification_service.dart';
import '../../utils/app_failure.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, this._profiles, this._notifications)
    : super(const AuthState()) {
    // Firebase сам хранит сессию: после перезапуска сюда придёт тот же
    // пользователь, и форма входа не появится.
    _subscription = _auth.watchUser().listen((user) {
      emit(
        AuthState(
          status: user == null ? AuthStatus.signedOut : AuthStatus.signedIn,
          user: user,
        ),
      );
    });
  }

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final NotificationService _notifications;
  late final StreamSubscription<AppUser?> _subscription;

  Future<void> signIn(String email, String password) {
    return _run(() => _auth.signIn(email, password));
  }

  Future<void> register({
    required String email,
    required String password,
    required UserProfile profile,
  }) {
    return _run(() async {
      final user = await _auth.register(email, password);
      await _profiles.saveProfile(user.id, profile);
    });
  }

  Future<void> sendPasswordReset(String email) {
    return _run(() => _auth.sendPasswordReset(email));
  }

  Future<void> signOut() async {
    final user = state.user;
    if (user == null) return;

    await _run(() async {
      await _forgetDevice(user.id);
      await _auth.signOut();
    });
  }

  /// После выхода на этот телефон не должны приходить чужие уведомления.
  /// Если связи нет, всё равно даём выйти.
  Future<void> _forgetDevice(String userId) async {
    try {
      await _notifications.cancelReminders();
      final token = await _notifications.getToken();
      if (token != null) await _profiles.removeDeviceToken(userId, token);
    } catch (_) {}
  }

  /// Общая обёртка: индикатор загрузки и обработка ошибок для всех действий.
  Future<void> _run(Future<void> Function() action) async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    try {
      await action();
      if (!isClosed) emit(state.copyWith(isBusy: false));
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isBusy: false, failure: AppFailure.from(error)));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

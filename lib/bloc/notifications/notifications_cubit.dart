import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/profile_repository.dart';
import '../../services/notification_service.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._service, this._profiles)
    : super(const NotificationsState()) {
    // Сначала подписываемся, потом запускаем сервис: иначе потеряем нажатие,
    // с которого приложение только что открылось.
    _taps = _service.openedTaskIds.listen((taskId) {
      emit(
        NotificationsState(
          isAllowed: state.isAllowed,
          token: state.token,
          openedTaskId: taskId,
        ),
      );
    });
    _ready = _service.initialize().catchError(addError);
  }

  final NotificationService _service;
  final ProfileRepository _profiles;
  late final StreamSubscription<String> _taps;
  late final Future<void> _ready;
  StreamSubscription<String>? _tokenChanges;

  /// После входа: спросить разрешение, получить токен и сохранить в профиль.
  Future<void> registerDevice(String userId) async {
    await _ready;
    try {
      final isAllowed = await _service.requestPermission();
      if (isClosed) return;
      emit(
        NotificationsState(
          isAllowed: isAllowed,
          token: state.token,
          openedTaskId: state.openedTaskId,
        ),
      );
      if (!isAllowed) return;

      // Firebase иногда меняет токен, тогда сохраняем новый.
      await _tokenChanges?.cancel();
      _tokenChanges = _service.tokenChanges.listen(
        (token) => _saveToken(userId, token),
      );

      final token = await _service.getToken();
      if (token != null) await _saveToken(userId, token);
    } catch (error, stackTrace) {
      // Нет сети или сервисов Google: приложение работает, но без push.
      addError(error, stackTrace);
    }
  }

  Future<void> _saveToken(String userId, String token) async {
    if (isClosed) return;
    emit(
      NotificationsState(
        isAllowed: state.isAllowed,
        token: token,
        openedTaskId: state.openedTaskId,
      ),
    );
    await _profiles.addDeviceToken(userId, token);
  }

  /// Экран перешёл к задаче, повторно открывать её не нужно.
  void consumeOpenedTask() {
    emit(NotificationsState(isAllowed: state.isAllowed, token: state.token));
  }

  @override
  Future<void> close() async {
    await _taps.cancel();
    await _tokenChanges?.cancel();
    return super.close();
  }
}

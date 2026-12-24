import 'package:equatable/equatable.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.isAllowed,
    this.token,
    this.openedTaskId,
  });

  /// null, пока разрешение не спрашивали.
  final bool? isAllowed;

  /// Адрес этого телефона в FCM.
  final String? token;

  /// На какую задачу перейти после нажатия на уведомление.
  /// Пустая строка — просто открыть список задач.
  final String? openedTaskId;

  @override
  List<Object?> get props => [isAllowed, token, openedTaskId];
}

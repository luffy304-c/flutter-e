import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../models/study_task.dart';

/// Вызывается системой, когда приложение свёрнуто или закрыто.
/// Работает в отдельном изоляте, поэтому Firebase запускаем заново.
/// Само уведомление на экран выводит Android.
@pragma('vm:entry-point')
Future<void> onBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('FCM в фоне: ${message.messageId}');
}

abstract interface class NotificationService {
  /// id задачи из уведомления, на которое нажали.
  /// Пустая строка — уведомление без задачи.
  Stream<String> get openedTaskIds;

  Future<void> initialize();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Stream<String> get tokenChanges;

  /// Заново ставит напоминания: за сутки до каждого дедлайна.
  Future<void> scheduleReminders(List<StudyTask> tasks, AppLocalizations l10n);
  Future<void> cancelReminders();
}

/// Push-уведомления приходят через Firebase Cloud Messaging,
/// напоминания о дедлайнах телефон показывает сам по расписанию.
class FirebaseNotificationService implements NotificationService {
  FirebaseNotificationService(this._messaging);

  final FirebaseMessaging _messaging;
  final _local = FlutterLocalNotificationsPlugin();
  final _openedTaskIds = StreamController<String>.broadcast();

  static const _taskIdKey = 'taskId';
  static const _reminderLeadTime = Duration(hours: 24);

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deadlines',
      'Deadlines',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF0B6E84),
    ),
  );

  @override
  Stream<String> get openedTaskIds => _openedTaskIds.stream;

  // В firebase_messaging 17 токены помечены устаревшими, но именно токен
  // принимает консоль Firebase для тестовой отправки.
  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenChanges => _messaging.onTokenRefresh;

  @override
  Future<void> initialize() async {
    tz_data.initializeTimeZones();

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) {
        _openedTaskIds.add(response.payload ?? '');
      },
    );

    // Канал с высокой важностью: уведомления всплывают сверху экрана.
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'deadlines',
            'Deadlines',
            importance: Importance.high,
          ),
        );

    // 1. Приложение открыто: Android сам push не показывает, выводим вручную.
    FirebaseMessaging.onMessage.listen(_showForegroundMessage);

    // 2. Приложение было свёрнуто, пользователь нажал на push.
    FirebaseMessaging.onMessageOpenedApp.listen(_openFromMessage);

    // 3. Приложение было закрыто и запустилось по нажатию.
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) _openFromMessage(initialMessage);

    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _openedTaskIds.add(launch?.notificationResponse?.payload ?? '');
    }
  }

  void _openFromMessage(RemoteMessage message) {
    _openedTaskIds.add(message.data[_taskIdKey] as String? ?? '');
  }

  Future<void> _showForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _local.show(
      id: message.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      notificationDetails: _details,
      payload: message.data[_taskIdKey] as String? ?? '',
    );
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  Future<void> scheduleReminders(
    List<StudyTask> tasks,
    AppLocalizations l10n,
  ) async {
    await cancelReminders();

    final now = DateTime.now();
    for (final task in tasks) {
      final remindAt = task.deadline.subtract(_reminderLeadTime);
      if (task.isDone || remindAt.isBefore(now)) continue;

      await _local.zonedSchedule(
        id: task.id.hashCode & 0x7fffffff,
        title: l10n.reminderTitle,
        body: '${task.subject}: ${task.title}',
        scheduledDate: tz.TZDateTime.from(remindAt, tz.UTC),
        notificationDetails: _details,
        // Неточный будильник: не требует особого разрешения Android.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: task.id,
      );
    }
  }

  @override
  Future<void> cancelReminders() => _local.cancelAllPendingNotifications();
}

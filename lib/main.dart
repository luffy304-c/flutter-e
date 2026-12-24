import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/auth_repository.dart';
import 'repositories/holidays_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/tasks_repository.dart';
import 'screens/setup_error_screen.dart';
import 'services/dio_client.dart';
import 'services/holidays_api.dart';
import 'services/notification_service.dart';

/// Локальные эмуляторы Firebase для автотестов:
/// flutter run --dart-define=USE_EMULATORS=true
const _useEmulators = bool.fromEnvironment('USE_EMULATORS');

/// Так эмулятор Android видит компьютер, на котором он запущен.
const _emulatorHost = '10.0.2.2';

Future<void> main() async {
  // Нужно вызвать до любых плагинов: Firebase, SharedPreferences.
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Настройки проекта берутся из android/app/google-services.json.
    await Firebase.initializeApp();
  } catch (error) {
    runApp(SetupErrorApp(details: '$error'));
    return;
  }
  if (_useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8080);
  }
  FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);

  // Читаем настройки до первого кадра, чтобы приложение сразу открылось
  // на сохранённом языке и в сохранённой теме.
  final preferences = await SharedPreferences.getInstance();
  final firestore = FirebaseFirestore.instance;

  runApp(
    UniPlanApp(
      settings: SettingsRepository(preferences),
      auth: FirebaseAuthRepository(FirebaseAuth.instance),
      profiles: FirestoreProfileRepository(firestore),
      tasks: FirestoreTasksRepository(firestore),
      holidays: HolidaysRepository(HolidaysApi(createDio()), preferences),
      notifications: FirebaseNotificationService(FirebaseMessaging.instance),
    ),
  );
}

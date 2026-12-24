import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan/bloc/auth/auth_cubit.dart';
import 'package:uniplan/bloc/auth/auth_state.dart';
import 'package:uniplan/bloc/holidays/holidays_cubit.dart';
import 'package:uniplan/bloc/holidays/holidays_state.dart';
import 'package:uniplan/bloc/notifications/notifications_cubit.dart';
import 'package:uniplan/bloc/settings/settings_cubit.dart';
import 'package:uniplan/bloc/tasks/tasks_cubit.dart';
import 'package:uniplan/bloc/tasks/tasks_state.dart';
import 'package:uniplan/l10n/app_localizations.dart';
import 'package:uniplan/models/holiday.dart';
import 'package:uniplan/models/user_profile.dart';
import 'package:uniplan/repositories/holidays_repository.dart';
import 'package:uniplan/repositories/settings_repository.dart';
import 'package:uniplan/utils/app_failure.dart';

import '../helpers/fakes.dart';

/// Даёт потокам и Future внутри кубита отработать.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  group('Вход', () {
    Future<(AuthCubit, TestApp)> open() async {
      final app = await TestApp.create(isSignedIn: false);
      final cubit = AuthCubit(app.auth, app.profiles, app.notifications);
      addTearDown(cubit.close);
      await settle();
      return (cubit, app);
    }

    test('без сохранённой сессии пользователь не вошёл', () async {
      final (cubit, _) = await open();
      expect(cubit.state.status, AuthStatus.signedOut);
    });

    test('неверный пароль даёт понятную ошибку', () async {
      final (cubit, app) = await open();
      app.auth.error = FirebaseException(
        plugin: 'firebase_auth',
        code: 'invalid-credential',
      );
      await cubit.signIn('a@b.kz', '123456');
      expect(cubit.state.failure, AppFailure.invalidCredentials);
      expect(cubit.state.isBusy, isFalse);
    });

    test('регистрация сохраняет имя и группу', () async {
      final (cubit, app) = await open();
      const profile = UserProfile(name: 'Дана', group: 'ИС-1');
      await cubit.register(
        email: 'a@b.kz',
        password: '123456',
        profile: profile,
      );
      await settle();
      expect(cubit.state.status, AuthStatus.signedIn);
      expect(app.profiles.data.value, profile);
    });

    test('выход удаляет токен телефона', () async {
      final (cubit, app) = await open();
      await cubit.signIn('a@b.kz', '123456');
      app.profiles.tokens.add('test-token');
      await settle();
      await cubit.signOut();
      await settle();
      expect(cubit.state.status, AuthStatus.signedOut);
      expect(app.profiles.tokens, isEmpty);
    });
  });

  group('Задачи', () {
    Future<(TasksCubit, TestApp)> open(TestApp app) async {
      final cubit = TasksCubit(
        tasks: app.tasks,
        settings: SettingsRepository(app.preferences),
        notifications: app.notifications,
        userId: 'u1',
      );
      addTearDown(cubit.close);
      await settle();
      return (cubit, app);
    }

    test('создание, изменение, отметка и удаление', () async {
      final (cubit, _) = await open(await TestApp.create());
      expect(cubit.state.status, TasksStatus.success);
      expect(cubit.state.tasks, isEmpty);

      await cubit.save(makeTask(id: ''));
      await settle();
      final created = cubit.state.tasks.single;
      expect(created.id, isNotEmpty);

      await cubit.save(created.copyWith(title: 'Новое название'));
      await settle();
      expect(cubit.state.tasks.single.title, 'Новое название');

      await cubit.toggleDone(cubit.state.tasks.single);
      await settle();
      expect(cubit.state.tasks.single.isDone, isTrue);

      await cubit.delete(cubit.state.tasks.single);
      await settle();
      expect(cubit.state.tasks, isEmpty);
    });

    test('поиск и переключатель фильтруют список', () async {
      final (cubit, app) = await open(
        await TestApp.create(
          tasks: [
            makeTask(id: '1', title: 'Отчёт', subject: 'Экономика'),
            makeTask(id: '2', title: 'Тест', subject: 'Базы данных'),
            makeTask(id: '3', title: 'Эссе', subject: 'История', isDone: true),
          ],
        ),
      );
      expect(cubit.state.visibleTasks.length, 2);

      cubit.search('базы');
      expect(cubit.state.visibleTasks.single.id, '2');

      cubit.search('');
      await cubit.setShowDone(true);
      expect(cubit.state.visibleTasks.single.id, '3');
      expect(SettingsRepository(app.preferences).loadShowDone(), isTrue);
    });

    test('ошибка базы: список с ошибкой, затем повтор', () async {
      final (cubit, app) = await open(await TestApp.create());
      app.tasks.data.addError(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      await settle();
      expect(cubit.state.status, TasksStatus.failure);
      expect(cubit.state.failure, AppFailure.permissionDenied);

      cubit.load();
      await settle();
      expect(cubit.state.status, TasksStatus.success);
    });

    test('неудачное сохранение возвращает false, список остаётся', () async {
      final (cubit, app) = await open(
        await TestApp.create(tasks: [makeTask()]),
      );
      app.tasks.error = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
      expect(await cubit.save(makeTask(id: '')), isFalse);
      expect(cubit.state.failure, AppFailure.network);
      expect(cubit.state.tasks.length, 1);
    });

    test('напоминания включаются и выключаются', () async {
      final (cubit, app) = await open(
        await TestApp.create(
          tasks: [
            makeTask(),
            makeTask(id: '2', isDone: true),
          ],
        ),
      );
      final l10n = lookupAppLocalizations(const Locale('ru'));

      await cubit.syncReminders(enabled: true, l10n: l10n);
      expect(app.notifications.scheduled.single.id, 't1');

      await cubit.syncReminders(enabled: false, l10n: l10n);
      expect(app.notifications.scheduled, isEmpty);
    });
  });

  group('Праздники из API', () {
    final nauryz = Holiday(
      date: DateTime(2026, 3, 21),
      localName: 'Наурыз мейрамы',
      name: 'Nauryz',
    );

    Future<HolidaysCubit> open(TestApp app) async {
      final cubit = HolidaysCubit(
        HolidaysRepository(app.api, app.preferences),
        year: 2026,
      );
      addTearDown(cubit.close);
      await settle();
      return cubit;
    }

    test('успешный ответ', () async {
      final cubit = await open(await TestApp.create(holidays: [nauryz]));
      expect(cubit.state.status, HolidaysStatus.success);
      expect(cubit.state.holidayOn(DateTime(2026, 3, 21, 15)), nauryz);
      expect(cubit.state.holidayOn(DateTime(2026, 3, 20)), isNull);
    });

    test('пустой ответ и ответ без тела', () async {
      expect(
        (await open(await TestApp.create(holidays: []))).state.status,
        HolidaysStatus.empty,
      );
      expect(
        (await open(await TestApp.create(holidays: null))).state.status,
        HolidaysStatus.empty,
      );
    });

    test('нет сети: ошибка, а после повтора данные', () async {
      final app = await TestApp.create(holidays: [nauryz]);
      app.api.error = DioException(requestOptions: RequestOptions());
      final cubit = await open(app);
      expect(cubit.state.status, HolidaysStatus.failure);
      expect(cubit.state.failure, AppFailure.network);

      app.api.error = null;
      await cubit.retry();
      expect(cubit.state.status, HolidaysStatus.success);
    });

    test('нет сети, но есть сохранённая копия', () async {
      final app = await TestApp.create(holidays: [nauryz]);
      await open(app);

      app.api.error = DioException(requestOptions: RequestOptions());
      final offline = await open(app);
      expect(offline.state.status, HolidaysStatus.success);
      expect(offline.state.isFromCache, isTrue);
      expect(offline.state.holidays, [nauryz]);
    });
  });

  test('язык, тема и напоминания восстанавливаются после запуска', () async {
    final app = await TestApp.create();
    final cubit = SettingsCubit(SettingsRepository(app.preferences));
    await cubit.changeLanguage('kk');
    await cubit.changeThemeMode(ThemeMode.dark);
    await cubit.setRemindersEnabled(false);
    await cubit.close();

    // Новый кубит с тем же хранилищем — это повторный запуск приложения.
    final restarted = SettingsCubit(SettingsRepository(app.preferences));
    addTearDown(restarted.close);
    expect(restarted.state.locale, const Locale('kk'));
    expect(restarted.state.themeMode, ThemeMode.dark);
    expect(restarted.state.remindersEnabled, isFalse);
  });

  test('токен устройства сохраняется в профиль', () async {
    final app = await TestApp.create();
    final cubit = NotificationsCubit(app.notifications, app.profiles);
    addTearDown(cubit.close);
    await cubit.registerDevice('u1');
    expect(cubit.state.isAllowed, isTrue);
    expect(app.profiles.tokens, {'test-token'});
  });
}

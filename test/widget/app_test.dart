import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan/models/study_task.dart';

import '../helpers/fakes.dart';

void main() {
  /// Размер обычного телефона, чтобы увидеть переполнения вёрстки.
  Future<void> pumpApp(WidgetTester tester, TestApp app) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();
  }

  testWidgets('форма входа проверяет поля', (tester) async {
    await pumpApp(tester, await TestApp.create(isSignedIn: false));

    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Заполни это поле'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), 'не почта');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pumpAndSettle();
    expect(find.textContaining('name@mail.kz'), findsOneWidget);
    expect(
      find.text('Пароль должен быть не короче 6 символов'),
      findsOneWidget,
    );
  });

  testWidgets('после входа открываются четыре вкладки', (tester) async {
    await pumpApp(tester, await TestApp.create(isSignedIn: false));

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.kz');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('Привет, Айгерим'), findsOneWidget);
  });

  testWidgets('вкладка помнит поиск после переключения', (tester) async {
    await pumpApp(
      tester,
      await TestApp.create(
        tasks: [
          makeTask(id: '1', title: 'Отчёт'),
          makeTask(id: '2', title: 'Эссе'),
        ],
      ),
    );

    await tester.tap(find.text('Задачи'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'эссе');
    await tester.pumpAndSettle();
    expect(find.text('Отчёт'), findsNothing);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Задачи'));
    await tester.pumpAndSettle();
    expect(find.text('Отчёт'), findsNothing);
    expect(find.text('Эссе'), findsOneWidget);
  });

  testWidgets('новая задача появляется в списке', (tester) async {
    await pumpApp(tester, await TestApp.create());
    await tester.tap(find.text('Задачи'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Курсовая');
    await tester.enterText(find.byType(TextFormField).at(1), 'Маркетинг');
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Сохранить'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Курсовая'), findsOneWidget);
    expect(find.text('Маркетинг · Домашняя'), findsOneWidget);
  });

  testWidgets('свайп удаляет задачу, «Вернуть» возвращает', (tester) async {
    await pumpApp(tester, await TestApp.create(tasks: [makeTask()]));
    await tester.tap(find.text('Задачи'));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Лабораторная 5'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Лабораторная 5'), findsNothing);

    await tester.tap(find.text('Вернуть'));
    await tester.pumpAndSettle();
    expect(find.text('Лабораторная 5'), findsOneWidget);
  });

  testWidgets('язык меняется без перезапуска', (tester) async {
    await pumpApp(tester, await TestApp.create());
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Қазақша'));
    await tester.pumpAndSettle();
    expect(find.text('Баптаулар'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('профиль редактируется', (tester) async {
    final app = await TestApp.create();
    await pumpApp(tester, app);
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Изменить профиль'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Дана Ким');
    await tester.enterText(find.byType(TextFormField).at(1), 'ИС-402');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Дана Ким'), findsOneWidget);
    expect(app.profiles.data.value.group, 'ИС-402');
  });

  testWidgets('нажатие на уведомление открывает задачу', (tester) async {
    final app = await TestApp.create(
      tasks: [makeTask(description: 'Нормализация до 3НФ')],
    );
    await pumpApp(tester, app);

    app.notifications.taps.add('t1');
    await tester.pumpAndSettle();
    expect(find.text('Нормализация до 3НФ'), findsOneWidget);
  });

  // Самый узкий телефон, крупный шрифт, все языки: ничего не должно вылезать.
  for (final language in ['ru', 'kk', 'en']) {
    testWidgets('вёрстка на узком экране: $language', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final app = await TestApp.create(
        savedSettings: {'language_code': language},
        tasks: [
          for (var i = 0; i < 6; i++)
            makeTask(
              id: '$i',
              title: 'Очень длинное название учебной задачи номер $i',
              subject: 'Разработка мобильных приложений',
              dueIn: Duration(days: i * 3 - 3),
              priority: TaskPriority.high,
            ),
        ],
      );
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();
      for (var tab = 1; tab < 4; tab++) {
        await tester.tap(find.byType(NavigationDestination).at(tab));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}

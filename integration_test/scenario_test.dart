import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uniplan/main.dart' as app;
import 'package:uniplan/widgets/done_button.dart';

/// Сквозной сценарий на устройстве с эмуляторами Firebase:
/// регистрация → вкладки → API → CRUD → настройки → профиль → выход → вход.
/// Как запустить, описано в .github/workflows/device.yml.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    final end = DateTime.now().add(const Duration(seconds: 40));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        throw TestFailure('Нет на экране: $finder');
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Ждём, пока закончатся анимации, но не дольше пары секунд.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    await tester.tap(finder.first);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(seconds: 1));
    await binding.takeScreenshot(name);
  }

  Finder tab(int index) => find.byType(NavigationDestination).at(index);
  Finder field(int index) => find.byType(TextFormField).at(index);
  Finder button(String text) => find.widgetWithText(FilledButton, text);

  testWidgets('сквозной сценарий', (tester) async {
    final email = 'student${Random().nextInt(1 << 30)}@test.kz';
    const password = 'secret123';

    app.main();
    await waitFor(tester, find.text('Вход'));
    await binding.convertFlutterSurfaceToImage();
    await shoot(tester, 'device_01_login');

    // Неправильные данные: такого пользователя нет.
    await tester.enterText(field(0), email);
    await tester.enterText(field(1), password);
    await tap(tester, button('Войти'));
    await waitFor(tester, find.text('Неверный email или пароль'));

    // Регистрация.
    await tap(tester, find.text('Нет аккаунта? Зарегистрироваться'));
    await tester.enterText(field(0), 'Айгерим Серик');
    await tester.enterText(field(1), 'ИС-401');
    await tester.enterText(field(2), email);
    await tester.enterText(field(3), password);
    await tester.enterText(field(4), password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await waitFor(tester, find.text('Привет, Айгерим'));
    expect(find.byType(NavigationDestination), findsNWidgets(4));

    // Создание задачи: запись в Firestore и чтение обратно.
    await tap(tester, tab(1));
    await tap(tester, find.byType(FloatingActionButton));
    await tester.enterText(field(0), 'Лабораторная 6');
    await tester.enterText(field(1), 'Базы данных');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(
      button('Сохранить'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, button('Сохранить'));
    await waitFor(tester, find.text('Лабораторная 6'));
    await shoot(tester, 'device_02_tasks');

    // Изменение.
    await tap(tester, find.text('Лабораторная 6'));
    await tap(tester, find.byIcon(Icons.edit_outlined));
    await tester.enterText(field(0), 'Лабораторная 7');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(
      button('Сохранить'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, button('Сохранить'));
    await waitFor(tester, find.text('Лабораторная 7'));
    await shoot(tester, 'device_03_details');
    await tap(tester, find.byType(BackButton));
    await waitFor(tester, find.byType(FloatingActionButton));

    // Отметка о выполнении.
    await tap(tester, find.byType(DoneButton));
    await waitFor(tester, find.text('Активных задач нет'));
    await tap(tester, find.text('Сделанные'));
    await waitFor(tester, find.text('Лабораторная 7'));

    // Удаление.
    await tester.drag(find.text('Лабораторная 7'), const Offset(-600, 0));
    await waitFor(tester, find.text('Сделанных задач пока нет'));

    // Праздники из настоящего API.
    await tap(tester, tab(2));
    await waitFor(tester, find.textContaining('Праздники Казахстана'));
    await shoot(tester, 'device_04_calendar');

    // Смена языка без перезапуска.
    await tap(tester, tab(3));
    await tap(tester, find.text('Қазақша'));
    await waitFor(tester, find.text('Баптаулар'));
    await tap(tester, find.text('Русский'));
    await waitFor(tester, find.text('Настройки'));

    // Профиль.
    await tap(tester, find.text('Изменить профиль'));
    await tester.enterText(field(1), 'ИС-402');
    await tap(tester, button('Сохранить'));
    await waitFor(tester, find.text('Группа ИС-402'));
    await shoot(tester, 'device_05_profile');

    // Выход и повторный вход: профиль пришёл из базы.
    await tester.scrollUntilVisible(
      find.text('Выйти из аккаунта'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Выйти из аккаунта'));
    await tap(tester, button('Выйти из аккаунта'));
    await waitFor(tester, find.text('Вход'));
    await tester.enterText(field(0), email);
    await tester.enterText(field(1), password);
    await tap(tester, button('Войти'));
    await waitFor(tester, find.text('Привет, Айгерим'));
  }, timeout: const Timeout(Duration(minutes: 8)));
}

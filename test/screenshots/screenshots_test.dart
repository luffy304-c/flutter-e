@Tags(['screenshots'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan/models/holiday.dart';
import 'package:uniplan/models/study_task.dart';

import '../helpers/fakes.dart';

/// Снимает экраны для отчёта и README:
/// flutter test --tags screenshots --run-skipped --update-goldens
void main() {
  setUpAll(() async {
    // В тестах Flutter рисует квадраты вместо букв, поэтому грузим шрифты.
    Future<void> load(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        final bytes = File(path).readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }

    await load('Onest', [
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/Onest-$weight.ttf',
    ]);
    await load('Unbounded', ['assets/fonts/Unbounded-SemiBold.ttf']);
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    await load('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  DateTime at(int daysFromNow, int hour, [int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + daysFromNow, hour, minute);
  }

  StudyTask task(
    String id,
    String title,
    String subject,
    TaskType type,
    DateTime deadline, {
    TaskPriority priority = TaskPriority.medium,
    bool isDone = false,
    String description = '',
  }) {
    return StudyTask(
      id: id,
      title: title,
      subject: subject,
      type: type,
      deadline: deadline,
      priority: priority,
      isDone: isDone,
      description: description,
    );
  }

  final tasks = [
    task(
      '0',
      'Сдать эссе по медиаплану',
      'Маркетинг',
      TaskType.homework,
      at(-2, 18),
    ),
    task(
      '1',
      'Лабораторная 6: индексы',
      'Базы данных',
      TaskType.lab,
      at(1, 23, 59),
      priority: TaskPriority.high,
      description:
          'Построить индексы для трёх запросов и сравнить планы выполнения. '
          'Отчёт в PDF, скриншоты EXPLAIN обязательны.',
    ),
    task(
      '2',
      'Подготовить слайды к защите',
      'Flutter',
      TaskType.project,
      at(3, 12),
      priority: TaskPriority.high,
    ),
    task(
      '3',
      'Решить задачи 14–20',
      'Статистика',
      TaskType.homework,
      at(3, 20),
    ),
    task(
      '4',
      'Экзамен',
      'Бизнес-анализ',
      TaskType.exam,
      at(3, 9),
      priority: TaskPriority.high,
    ),
    task('5', 'Прочитать главу 4', 'Менеджмент', TaskType.other, at(5, 21)),
    task(
      '6',
      'Курсовая, первая глава',
      'Экономика',
      TaskType.project,
      at(16, 23, 59),
    ),
    task(
      '7',
      'Конспект лекции',
      'Менеджмент',
      TaskType.homework,
      at(-3, 12),
      isDone: true,
    ),
    task(
      '8',
      'Лабораторная 5',
      'Базы данных',
      TaskType.lab,
      at(-5, 12),
      isDone: true,
    ),
    task(
      '9',
      'Тест по модулю 2',
      'Статистика',
      TaskType.exam,
      at(-7, 12),
      isDone: true,
    ),
  ]..sort((a, b) => a.deadline.compareTo(b.deadline));

  final year = DateTime.now().year;
  final holidays = [
    for (final (month, day, local, name) in const [
      (1, 1, 'Жаңа жыл', "New Year's Day"),
      (3, 8, 'Халықаралық әйелдер күні', "International Women's Day"),
      (3, 21, 'Наурыз мейрамы', 'Nauryz'),
      (12, 16, 'Тәуелсіздік күні', 'Independence Day'),
    ])
      Holiday(date: DateTime(year, month, day), localName: local, name: name),
  ];

  Future<void> open(
    WidgetTester tester, {
    bool isSignedIn = true,
    String language = 'ru',
    String theme = 'light',
    List<StudyTask>? data,
  }) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final app = await TestApp.create(
      isSignedIn: isSignedIn,
      tasks: data ?? tasks,
      holidays: holidays,
      savedSettings: {'language_code': language, 'theme_mode': theme},
    );
    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();
    // Картинки из assets в тестах нужно загрузить явно.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/$name.png'),
    );
  }

  // Тесты рисуют тени чёрной рамкой. Для снимков включаем настоящие,
  // а в конце возвращаем как было: этого требует сам Flutter.
  void screenshots(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      try {
        await body(tester);
      } finally {
        debugDisableShadows = true;
      }
    });
  }

  Future<void> openTab(WidgetTester tester, int index) async {
    await tester.tap(find.byType(NavigationDestination).at(index));
    await tester.pumpAndSettle();
  }

  screenshots('вход и регистрация', (tester) async {
    await open(tester, isSignedIn: false);
    await shoot(tester, '01_login');
    await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
    await shoot(tester, '02_register');
    await tester.tap(find.widgetWithText(FilledButton, 'Создать аккаунт'));
    await shoot(tester, '03_validation');
  });

  screenshots('главная и задачи', (tester) async {
    await open(tester);
    await shoot(tester, '04_home');
    await openTab(tester, 1);
    await shoot(tester, '05_tasks');
    await tester.tap(find.text('Лабораторная 6: индексы'));
    await shoot(tester, '06_details');
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await shoot(tester, '07_form');
  });

  screenshots('календарь и профиль', (tester) async {
    await open(tester);
    await openTab(tester, 2);
    await shoot(tester, '08_calendar');
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await shoot(tester, '09_holidays');
    await openTab(tester, 3);
    await shoot(tester, '10_profile');
  });

  screenshots('тёмная тема, казахский, пустой список', (tester) async {
    await open(tester, theme: 'dark', language: 'kk');
    await shoot(tester, '11_home_dark_kk');
    await openTab(tester, 1);
    await shoot(tester, '12_tasks_dark_kk');
  });

  screenshots('английский профиль в тёмной теме', (tester) async {
    await open(tester, theme: 'dark', language: 'en');
    await openTab(tester, 3);
    await shoot(tester, '13_profile_dark_en');
  });

  screenshots('пустое состояние', (tester) async {
    await open(tester, data: const []);
    await shoot(tester, '14_empty');
  });
}

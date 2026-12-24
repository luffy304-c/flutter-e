import 'package:flutter/material.dart';

/// Показывается разработчику, если Firebase не настроен.
/// Без этого экрана приложение просто закрылось бы без объяснений.
class SetupErrorApp extends StatelessWidget {
  const SetupErrorApp({super.key, required this.details});

  final String details;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Onest'),
      home: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Firebase не настроен',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Положи файл google-services.json в папку android/app '
                'и собери приложение заново. Шаги описаны в docs/FIREBASE.md.',
              ),
              const SizedBox(height: 24),
              SelectableText(details, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

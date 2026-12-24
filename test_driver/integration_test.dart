import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Сохраняет снимки с устройства на компьютер.
Future<void> main() {
  return integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      final file = File('out/device/$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      return true;
    },
  );
}

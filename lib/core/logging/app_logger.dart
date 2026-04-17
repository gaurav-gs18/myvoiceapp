import 'package:logging/logging.dart';

class AppLogger {
  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;

    Logger.root.level = Level.ALL;
    hierarchicalLoggingEnabled = true;

    Logger.root.onRecord.listen((record) {
      final timestamp = record.time.toIso8601String();
      final level = record.level.name.padRight(8);
      final logger = record.loggerName.padRight(25);
      final message = record.message;

      print('[$timestamp] $level $logger $message');

      if (record.error != null) {
        print('  Error: ${record.error}');
      }
      if (record.stackTrace != null) {
        print('  StackTrace: ${record.stackTrace}');
      }
    });

    _initialized = true;
  }

  static void setLevel(Level level) {
    Logger.root.level = level;
  }
}

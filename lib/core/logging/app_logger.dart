import 'dart:developer' as developer;

/// Minimal, privacy-conscious logging wrapper.
///
/// Never pass raw child-identifiable data, story text, or voice data into
/// these methods -- only technical/diagnostic information.
class AppLogger {
  const AppLogger._();

  static void info(String message, {String name = 'talia_story'}) {
    developer.log(message, name: name, level: 800);
  }

  static void warning(String message, {String name = 'talia_story'}) {
    developer.log(message, name: name, level: 900);
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'talia_story',
  }) {
    developer.log(
      message,
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

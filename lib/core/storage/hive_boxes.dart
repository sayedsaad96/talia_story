import 'package:hive_flutter/hive_flutter.dart';

/// Local persistence for user state.
///
/// No child-identifiable data is stored -- only preferences, favorites,
/// reading progress, and reading history keyed by story id
/// (`08_TECHNICAL_ARCHITECTURE.md` §6, §12: privacy).
class HiveBoxes {
  const HiveBoxes._();

  static const settings = 'settings_box';
  static const favorites = 'favorites_box';
  static const progress = 'progress_box';
  static const history = 'history_box';

  static bool _initialized = false;

  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(settings),
      Hive.openBox<dynamic>(favorites),
      Hive.openBox<dynamic>(progress),
      Hive.openBox<dynamic>(history),
    ]);
    _initialized = true;
  }
}

import 'package:flutter/widgets.dart';
import '../config/hex_template_config.dart';
import 'database_service.dart';
import 'storage_service.dart';

/// Library initializer for `hex_flutter_template`.
class HexTemplate {
  HexTemplate._();

  static HexTemplateConfig _config = const HexTemplateConfig();

  /// Active runtime configuration.
  static HexTemplateConfig get config => _config;

  /// Initializes core services required by `hex_flutter_template`.
  ///
  /// Call this in your host app's `main()` before `runApp(...)`.
  /// Pass `HexTemplateConfig(useLocalDatabase: false, apiBaseUrl: ...)` when
  /// using a REST API instead of local SQLite.
  static Future<void> init({
    HexTemplateConfig config = const HexTemplateConfig(),
  }) async {
    WidgetsFlutterBinding.ensureInitialized();
    _config = config;

    try {
      await StorageService.init();
    } catch (e) {
      debugPrint('StorageService init error: $e');
    }

    if (config.useLocalDatabase) {
      try {
        await DatabaseService.instance.database;
      } catch (e) {
        debugPrint('DatabaseService init error: $e');
      }
    }
  }
}

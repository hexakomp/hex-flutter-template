import 'app_config.dart';
import 'app_strings.dart';

/// Runtime configuration for initializing the `hex_flutter_template` library.
class HexTemplateConfig {
  /// Base URL used by [ApiClient] when connecting to a REST backend.
  final String apiBaseUrl;

  /// Request timeout used by [ApiClient].
  final Duration apiTimeout;

  /// Local SQLite database filename when [useLocalDatabase] is `true`.
  final String databaseName;

  /// Salt used for local SQLite password hashing when [useLocalDatabase] is `true`.
  final String authSalt;

  /// Application title used by [HexApp].
  final String appTitle;

  /// Whether to initialize the local SQLite database during [HexTemplate.init].
  ///
  /// Set to `false` when the host app uses a REST API backend instead of SQLite.
  final bool useLocalDatabase;

  const HexTemplateConfig({
    this.apiBaseUrl = AppConfig.apiBaseUrl,
    this.apiTimeout = AppConfig.apiTimeout,
    this.databaseName = AppConfig.databaseName,
    this.authSalt = AppConfig.authSalt,
    this.appTitle = AppStrings.appTitle,
    this.useLocalDatabase = true,
  });
}

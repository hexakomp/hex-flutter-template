/// Global application configuration and environment settings.
class AppConfig {
  AppConfig._();

  /// Default API base URL (can be configured via --dart-define in production)
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  /// Salt used for deterministic password hashing in local SQLite demo mode.
  /// NOTE: In a production environment connected to a real backend, passwords must
  /// be sent securely over TLS/HTTPS and hashed server-side (e.g. bcrypt/Argon2).
  static const String authSalt = String.fromEnvironment(
    'AUTH_SALT',
    defaultValue: 'hex_app_salt_v1',
  );

  /// Local SQLite database filename (customize per project)
  static const String databaseName = 'hex_app.db';

  /// Network timeout configuration
  static const Duration apiTimeout = Duration(seconds: 15);
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/hex_template_config.dart';
import '../network/api_client.dart';
import '../services/database_service.dart';
import '../services/hex_template.dart';
import '../services/storage_service.dart';

/// Provider for runtime library configuration.
final hexTemplateConfigProvider = Provider<HexTemplateConfig>((ref) {
  return HexTemplate.config;
});

/// Provider for DatabaseService instance.
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});

/// Provider for StorageService instance.
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService.instance;
});

/// Provider for ApiClient instance.
final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(hexTemplateConfigProvider);
  return ApiClient(
    baseUrl: config.apiBaseUrl,
    timeout: config.apiTimeout,
  );
});

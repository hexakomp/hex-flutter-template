/// Core module public barrel export.
library;

// Config
export 'config/api_endpoints.dart';
export 'config/app_config.dart';
export 'config/app_strings.dart';
export 'config/hex_template_config.dart';

// Dependency Injection
export 'di/core_providers.dart';

// Network
export 'network/api_client.dart';
export 'network/api_exception.dart';

// Services
export 'services/database_service.dart';
export 'services/hex_template.dart';
export 'services/storage_service.dart';

// Theme
export 'theme/app_colors.dart';
export 'theme/app_theme.dart';
export 'theme/theme_provider.dart';

// Widgets
export 'widgets/app_badge.dart';
export 'widgets/app_button.dart';
export 'widgets/app_list_view.dart';
export 'widgets/app_metric_card.dart';
export 'widgets/app_shell.dart';
export 'widgets/app_sidebar.dart';
export 'widgets/app_text_field.dart';
export 'widgets/custom_dialog.dart';
export 'widgets/file_picker_field.dart';
export 'widgets/searchable_dropdown.dart';
export 'widgets/theme_toggle_button.dart';
export 'widgets/web_pointer_blocker.dart';

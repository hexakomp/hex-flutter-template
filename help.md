# `hex_flutter_template` — Help & Usage Guide (`libv1`)

Complete reference for importing, configuring, extending, and maintaining `hex_flutter_template` as a Flutter library.

---

## 1. Import from GitHub in a Host App

Add `hex_flutter_template` to your host app's `pubspec.yaml`:

```yaml
dependencies:
  hex_flutter_template:
    git:
      url: https://github.com/hexakomp/hex-flutter-template.git
      ref: libv1
```

Install or pull the latest `libv1` commits in your host app:

```bash
flutter pub get
flutter pub upgrade hex_flutter_template
```

Import the library anywhere in your host app:

```dart
import 'package:hex_flutter_template/hex_flutter_template.dart';
```

---

## 2. Initialize the Library (`main.dart`)

Call `HexTemplate.init()` before `runApp(...)`, and wrap your app in `ProviderScope`.

### Option A — Local SQLite Mode (Default)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hex_flutter_template/hex_flutter_template.dart';

void main() async {
  await HexTemplate.init();
  runApp(const ProviderScope(child: HexApp()));
}
```

### Option B — REST API Host App (No SQLite)

Set `useLocalDatabase: false` so SQLite is not initialized, configure `apiBaseUrl`, and override repository providers in `ProviderScope`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hex_flutter_template/hex_flutter_template.dart';

void main() async {
  await HexTemplate.init(
    config: const HexTemplateConfig(
      useLocalDatabase: false,
      apiBaseUrl: 'https://api.yourapp.com/api/v1',
      apiTimeout: Duration(seconds: 15),
      appTitle: 'My Host App',
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(MyRestAuthRepository()),
        entityRepositoryProvider.overrideWithValue(MyRestEntityRepository()),
      ],
      child: const HexApp(),
    ),
  );
}
```

### `HexTemplateConfig` Options

| Option | Default | Description |
| :--- | :--- | :--- |
| `apiBaseUrl` | `AppConfig.apiBaseUrl` | Base URL used by `apiClientProvider` (`ApiClient`) |
| `apiTimeout` | `AppConfig.apiTimeout` | Request timeout for `ApiClient` |
| `databaseName` | `AppConfig.databaseName` | SQLite database filename when `useLocalDatabase` is `true` |
| `authSalt` | `AppConfig.authSalt` | Salt used by `DatabaseService.hashPassword` |
| `appTitle` | `AppStrings.appTitle` | Default title used by `HexApp` |
| `useLocalDatabase` | `true` | Set to `false` for REST-API-only host apps |

---

## 3. Scaffold New Features (Lego Structure)

Generate a new Lego feature module inside your host app's `lib/features/<feature_name>/`:

```bash
dart run hex_flutter_template:add_feature <feature_name>
```

Example:

```bash
dart run hex_flutter_template:add_feature product
```

This creates:

```text
lib/features/product/
├── product.dart                  # Public barrel export (import ONLY this file)
└── src/
    ├── models/product_model.dart
    ├── services/product_repository.dart
    ├── screens/product_screen.dart
    ├── widgets/
    └── product_provider.dart
```

---

## 4. Register Sidebar Menu Items & Routes

Scaffolding a feature creates its files under `lib/features/`, **not** its sidebar entry or route.

### 4.1 Add Sidebar Menu Items (`navItemsProvider`)

Override `navItemsProvider` in your root `ProviderScope`:

```dart
navItemsProvider.overrideWithValue([
  ...AppSidebar.defaultNavItems,
  const NavItem(
    label: 'Product',
    icon: Icons.shopping_bag_outlined,
    route: '/product',
  ),
]),
```

### 4.2 Add Routes (`routerProvider` + `createHexRouter`)

Override `routerProvider` in `ProviderScope` to register extra routes inside `AppShell` (`extraShellRoutes`) or outside `AppShell` (`extraRootRoutes`):

```dart
import 'package:go_router/go_router.dart';
import 'package:hex_flutter_template/hex_flutter_template.dart';
import 'features/product/product.dart';

ProviderScope(
  overrides: [
    navItemsProvider.overrideWithValue([
      ...AppSidebar.defaultNavItems,
      const NavItem(
        label: 'Product',
        icon: Icons.shopping_bag_outlined,
        route: '/product',
      ),
    ]),
    routerProvider.overrideWith((ref) => createHexRouter(
      ref,
      extraShellRoutes: [
        GoRoute(
          path: '/product',
          builder: (context, state) => const ProductScreen(),
        ),
      ],
    )),
  ],
  child: const HexApp(),
)
```

### 4.3 Using Your Own `MaterialApp.router` & `GoRouter`

If your host app manages its own `GoRouter`, compose the library's route helpers directly:
- `hexAuthRoutes()` (`/login`, `/register`)
- `hexShellRoutes(extraShellRoutes: [...])` (`/dashboard`, `/entities`, plus your routes wrapped in `AppShell`)
- `HexAuthListenable(ref)` as `refreshListenable` for auth redirect guards.

---

## 5. Lego Architecture Skill for AI Agents

This repository includes an AI agent skill at `.agents/skills/hex-lego-architecture/SKILL.md`.

Because `git:` dependencies live in Dart's `.pub-cache` rather than your host app's workspace, copy `.agents/skills/hex-lego-architecture/` into your host app's `.agents/skills/` (or your global skills directory) so your AI coding assistant automatically follows:
- Feature-first `<feature>/<feature>.dart` + `src/` structure
- Barrel-only cross-feature imports
- Reusing `hex_flutter_template` widgets and services
- REST API vs SQLite repository overrides and `navItemsProvider` / `routerProvider` wiring

---

## 6. Available Library Exports

- **App & Routing**: `HexApp`, `AppRouter`, `routerProvider`, `createHexRouter`, `hexAuthRoutes`, `hexShellRoutes`, `HexAuthListenable`
- **Config & Init**: `HexTemplate`, `HexTemplateConfig`, `AppConfig`, `AppStrings`, `ApiEndpoints`
- **DI & Services**: `hexTemplateConfigProvider`, `databaseServiceProvider`, `storageServiceProvider`, `apiClientProvider`, `DatabaseService`, `StorageService`, `ApiClient`, `ApiException`
- **Theme**: `AppTheme`, `AppColors`, `themeModeProvider`
- **UI Widgets**: `AppShell`, `AppSidebar`, `NavItem`, `navItemsProvider`, `ThemeToggleButton`, `AppButton`, `AppTextField`, `AppBadge`, `AppMetricCard`, `AppListView`, `SearchableDropdown`, `FilePickerField`, `CustomDialog`, `WebPointerBlocker`
- **Starter Features**: `auth` (`authProvider`, `authRepositoryProvider`, `IAuthRepository`, `LoginScreen`, `RegisterScreen`, etc.), `dashboard` (`DashboardScreen`, `dashboardProvider`), `entity` (`entityProvider`, `entityRepositoryProvider`, `IEntityRepository`, `EntityListScreen`, `EntityFormScreen`), `ai_chat` (`AiChatSidebar`, `chatSidebarOpenProvider`, `aiChatProvider`)

---

## 7. Development & Verification Commands

Run at the library root:

```bash
flutter pub get
flutter analyze
flutter test
```

Verify the example host app:

```bash
cd example
flutter pub get
flutter analyze
```

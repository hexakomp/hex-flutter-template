---
name: hex-lego-architecture
description: Enforces the Hex Flutter Lego architecture in host apps that import hex_flutter_template. Use when creating new features, screens, repositories, or wiring routing/DI in the host app.
---

# Hex Flutter Lego Architecture

Follow these rules whenever building or extending a host app that imports `package:hex_flutter_template/hex_flutter_template.dart`.

## 1. Feature-First "Lego" Folder Structure

Every feature in the host app MUST live under `lib/features/<feature_name>/` with a single public barrel file and private `src/` internals:

```text
lib/features/<feature_name>/
├── <feature_name>.dart              # Public barrel export (ONLY file imported by other features/app)
└── src/
    ├── models/                      # Immutable data models
    ├── services/                    # Repository interface + REST/SQLite implementation
    ├── screens/                     # Feature screens
    ├── widgets/                     # Feature-specific widgets (optional)
    └── <feature_name>_provider.dart # Riverpod StateNotifier & providers
```

You can scaffold a new feature automatically with:

```bash
dart run hex_flutter_template:add_feature <feature_name>
```

## 2. Strict Barrel-Only Imports

- **NEVER** import `src/` from another feature or from `app.dart`.
- Always import via the feature's barrel: `import 'package:<host_app>/features/<feature>/<feature>.dart';`
- Always import shared library primitives from `package:hex_flutter_template/hex_flutter_template.dart`.

## 3. Reuse Library Primitives

Before creating custom UI or infrastructure in the host app, reuse what `hex_flutter_template` already exports:

- **Layout & Navigation**: `AppShell`, `AppSidebar`, `ThemeToggleButton`, `WebPointerBlocker`
- **UI Kit**: `AppButton`, `AppTextField`, `AppBadge`, `AppMetricCard`, `AppListView`, `SearchableDropdown`, `FilePickerField`, `CustomDialog`
- **Theme**: `AppTheme.lightTheme`, `AppTheme.darkTheme`, `AppColors`, `themeModeProvider`
- **Networking & Storage**: `ApiClient` (`apiClientProvider`), `ApiException`, `StorageService` (`storageServiceProvider`), `DatabaseService` (`databaseServiceProvider`)

## 4. REST API vs SQLite Repository Pattern

Always define a repository interface (`abstract class I<Feature>Repository`) and inject it into your Riverpod `StateNotifier`.

### If the host app uses a REST API:
1. Initialize without SQLite in `main()`:
   ```dart
   await HexTemplate.init(
     config: const HexTemplateConfig(
       useLocalDatabase: false,
       apiBaseUrl: 'https://your-api.example.com',
     ),
   );
   ```
2. Implement `IAuthRepository`, `IEntityRepository`, and your own feature repositories using `ApiClient` (from `ref.watch(apiClientProvider)`).
3. Override the library's repository providers in the root `ProviderScope`:
   ```dart
   ProviderScope(
     overrides: [
       authRepositoryProvider.overrideWithValue(MyRestAuthRepository(apiClient)),
       entityRepositoryProvider.overrideWithValue(MyRestEntityRepository(apiClient)),
     ],
     child: const MyHostApp(),
   );
   ```

### If the host app uses local SQLite:
1. Call `await HexTemplate.init()` (with `useLocalDatabase: true`, the default).
2. Use `DatabaseService.instance` in your local repository implementations.

## 5. Routing & Sidebar Menu Integration

Creating a feature with `add_feature` generates the files under `lib/features/<name>/`, **not** the menu item or route. To make the new feature appear in the sidebar and be navigable:

1. **Register the sidebar item** via `navItemsProvider` in `ProviderScope(overrides: [...])`:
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
2. **Register the route** via `routerProvider` + `createHexRouter` (or your own `GoRouter` using `hexAuthRoutes()` and `hexShellRoutes()`):
   ```dart
   routerProvider.overrideWith((ref) => createHexRouter(
     ref,
     extraShellRoutes: [
       GoRoute(
         path: '/product',
         builder: (context, state) => const ProductScreen(),
       ),
     ],
   )),
   ```
   Also attach `HexAuthListenable(ref)` as `refreshListenable` if building a custom `GoRouter`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/config/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/widgets/app_shell.dart';
import 'features/auth/auth.dart';
import 'features/dashboard/dashboard.dart';
import 'features/entity/entity.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Root Application Widget
// ──────────────────────────────────────────────────────────────────────────────

/// Root Application Widget.
class HexApp extends ConsumerWidget {
  const HexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Router Provider
// ──────────────────────────────────────────────────────────────────────────────

/// Provides the [GoRouter] instance wired to Riverpod auth state.
/// The router re-evaluates its redirect guard whenever [authProvider] changes.
final routerProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthListenable(ref);
  ref.onDispose(authListenable.dispose);

  return GoRouter(
    navigatorKey: AppRouter.rootNavigatorKey,
    initialLocation: '/dashboard',
    refreshListenable: authListenable,
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = ref.read(authProvider).isAuthenticated;
      final isAuthRoute =
          state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isAuthenticated && !isAuthRoute) return '/login';
      if (isAuthenticated && isAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        navigatorKey: AppRouter.shellNavigatorKey,
        builder: (context, state, child) {
          return AppShell(
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/entities',
            builder: (context, state) => const EntityListScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (context, state) => const EntityFormScreen(),
              ),
              GoRoute(
                path: 'edit/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'];
                  return EntityFormScreen(entityId: id);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

// ──────────────────────────────────────────────────────────────────────────────
// Navigator Keys
// ──────────────────────────────────────────────────────────────────────────────

/// Holds shared [GlobalKey]s for navigator access.
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>();
}

// ──────────────────────────────────────────────────────────────────────────────
// Auth Listenable
// ──────────────────────────────────────────────────────────────────────────────

/// A [ChangeNotifier] that notifies [GoRouter]'s [refreshListenable] whenever
/// the authentication state changes, triggering a redirect re-evaluation.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    _subscription = ref.listen<AuthState>(
      authProvider,
      (_, __) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

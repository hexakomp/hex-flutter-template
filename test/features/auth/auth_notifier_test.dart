import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hex_flutter_template/core/services/database_service.dart';
import 'package:hex_flutter_template/core/services/storage_service.dart';
import 'package:hex_flutter_template/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late DatabaseService dbService;
  late StorageService storageService;
  late AuthRepository authRepository;
  late ProviderContainer container;
  late AuthNotifier authNotifier;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storageService = StorageService.withPrefs(prefs);

    db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE ${DatabaseService.tableUsers} (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              email TEXT UNIQUE NOT NULL,
              password TEXT NOT NULL,
              token TEXT,
              created_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    dbService = DatabaseService.withDatabase(db);

    authRepository = AuthRepository(
      dbService: dbService,
      storageService: storageService,
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
      ],
    );

    authNotifier = container.read(authProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('AuthNotifier State Management Tests', () {
    test('Initial unauthenticated state', () {
      final state = container.read(authProvider);
      expect(state.isAuthenticated, isFalse);
      expect(state.currentUser, isNull);
      expect(state.isLoading, isFalse);
      expect(authNotifier.isAuthenticated, isFalse);
    });

    test('Successful registration and state update', () async {
      final success = await authNotifier.register(
        name: 'Jane Doe',
        email: 'jane@example.com',
        password: 'Password123',
      );

      final state = container.read(authProvider);
      expect(success, isTrue);
      expect(state.isAuthenticated, isTrue);
      expect(state.currentUser?.email, equals('jane@example.com'));
      expect(state.currentUser?.name, equals('Jane Doe'));
      expect(storageService.getAuthToken(), isNotNull);
    });

    test('Duplicate email registration returns false and sets errorMessage', () async {
      await authNotifier.register(
        name: 'Jane Doe',
        email: 'jane@example.com',
        password: 'Password123',
      );

      final secondAttempt = await authNotifier.register(
        name: 'Jane Clone',
        email: 'jane@example.com',
        password: 'Password123',
      );

      final state = container.read(authProvider);
      expect(secondAttempt, isFalse);
      expect(state.errorMessage, contains('already exists'));
    });

    test('Login with valid and invalid credentials', () async {
      // Create user first
      await authRepository.register(
        name: 'John Smith',
        email: 'john@example.com',
        password: 'Secret123Password',
      );

      // 1. Invalid password
      final failResult = await authNotifier.login('john@example.com', 'wrong-pass');
      expect(failResult, isFalse);
      expect(container.read(authProvider).errorMessage, contains('Invalid email or password'));
      expect(container.read(authProvider).isAuthenticated, isFalse);

      // 2. Valid password
      final passResult = await authNotifier.login('john@example.com', 'Secret123Password');
      expect(passResult, isTrue);
      expect(container.read(authProvider).isAuthenticated, isTrue);
      expect(container.read(authProvider).currentUser?.name, equals('John Smith'));
    });

    test('Logout clears session and user state', () async {
      await authNotifier.register(
        name: 'Test',
        email: 'test@example.com',
        password: 'pass',
      );

      expect(container.read(authProvider).isAuthenticated, isTrue);

      await authNotifier.logout();

      expect(container.read(authProvider).isAuthenticated, isFalse);
      expect(container.read(authProvider).currentUser, isNull);
      expect(storageService.getAuthToken(), isNull);
    });
  });
}

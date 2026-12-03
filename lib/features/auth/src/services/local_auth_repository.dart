import 'dart:convert';
import 'package:hex_flutter_template/core/network/api_client.dart';
import 'package:hex_flutter_template/core/network/api_exception.dart';
import 'package:hex_flutter_template/core/services/database_service.dart';
import 'package:hex_flutter_template/core/services/storage_service.dart';
import '../models/login_request.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';

/// Authentication repository handling local SQLite queries.
/// Implements [IAuthRepository] for clean mock injection in tests.
class AuthRepository implements IAuthRepository {
  final DatabaseService _dbService;
  final StorageService _storageService;
  final ApiClient _apiClient;

  AuthRepository({
    DatabaseService? dbService,
    StorageService? storageService,
    ApiClient? apiClient,
  })  : _dbService = dbService ?? DatabaseService.instance,
        _storageService = storageService ?? StorageService.instance,
        _apiClient = apiClient ?? ApiClient();

  /// Provides access to the API client for optional remote synchronization.
  ApiClient get apiClientForTesting => _apiClient;

  @override
  Future<UserModel> login(LoginRequest request) async {
    final hashedPassword = DatabaseService.hashPassword(
      request.password,
      request.email.toLowerCase(),
    );

    // Check local SQLite database with hashed password comparison
    final results = await _dbService.query(
      DatabaseService.tableUsers,
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [request.email.toLowerCase(), hashedPassword],
      limit: 1,
    );

    if (results.isEmpty) {
      throw const ApiException(
        message: 'Invalid email or password. Please check your credentials.',
        statusCode: 401,
      );
    }

    final userMap = results.first;
    final token = userMap['token']?.toString() ?? 'jwt-token-${DateTime.now().millisecondsSinceEpoch}';
    final user = UserModel.fromMap(userMap).copyWith(token: token);

    // Persist session
    await _storageService.setAuthToken(token);
    await _storageService.setUserData(jsonEncode(user.toJson()));

    return user;
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    // Check if email already exists
    final existing = await _dbService.query(
      DatabaseService.tableUsers,
      where: 'LOWER(email) = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      throw const ApiException(
        message: 'An account with this email already exists.',
        statusCode: 409,
      );
    }

    final id = 'user-${DateTime.now().millisecondsSinceEpoch}';
    final token = 'jwt-token-$id';
    final createdAt = DateTime.now();
    final hashedPassword = DatabaseService.hashPassword(password, cleanEmail);

    final user = UserModel(
      id: id,
      name: name.trim(),
      email: cleanEmail,
      token: token,
      createdAt: createdAt,
    );

    // Insert with hashed password
    await _dbService.insert(DatabaseService.tableUsers, {
      'id': id,
      'name': name.trim(),
      'email': cleanEmail,
      'password': hashedPassword,
      'token': token,
      'created_at': createdAt.toIso8601String(),
    });

    // Persist session
    await _storageService.setAuthToken(token);
    await _storageService.setUserData(jsonEncode(user.toJson()));

    return user;
  }

  @override
  UserModel? getCurrentUser() {
    final userJson = _storageService.getUserData();
    if (userJson != null && userJson.isNotEmpty) {
      try {
        final map = jsonDecode(userJson) as Map<String, dynamic>;
        return UserModel.fromJson(map);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await _storageService.clearSession();
  }
}

/// Centralized API endpoint constants.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.example.com/api/v1';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';

  // Entity endpoints
  static const String entities = '/entities';
  static String entityById(String id) => '/entities/$id';
}

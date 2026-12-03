import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../services/storage_service.dart';
import 'api_exception.dart';

/// Core REST API client supporting standard HTTP verbs and automatic JWT injection.
class ApiClient {
  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  ApiClient({
    this.baseUrl = 'https://api.example.com',
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  /// Builds standard headers including Authorization token if available.
  Map<String, String> _buildHeaders({Map<String, String>? extraHeaders}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    try {
      final token = StorageService.instance.getAuthToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (_) {
      // StorageService might not be initialized in test mock setups
    }

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    return headers;
  }

  /// Sends a GET request
  Future<dynamic> get(String endpoint, {Map<String, String>? headers, Map<String, dynamic>? queryParams}) async {
    final uri = _buildUri(endpoint, queryParams);
    return _send(() => _client.get(uri, headers: _buildHeaders(extraHeaders: headers)));
  }

  /// Sends a POST request
  Future<dynamic> post(String endpoint, {dynamic body, Map<String, String>? headers}) async {
    final uri = _buildUri(endpoint);
    final encodedBody = body != null ? jsonEncode(body) : null;
    return _send(() => _client.post(uri, headers: _buildHeaders(extraHeaders: headers), body: encodedBody));
  }

  /// Sends a PUT request
  Future<dynamic> put(String endpoint, {dynamic body, Map<String, String>? headers}) async {
    final uri = _buildUri(endpoint);
    final encodedBody = body != null ? jsonEncode(body) : null;
    return _send(() => _client.put(uri, headers: _buildHeaders(extraHeaders: headers), body: encodedBody));
  }

  /// Sends a DELETE request
  Future<dynamic> delete(String endpoint, {dynamic body, Map<String, String>? headers}) async {
    final uri = _buildUri(endpoint);
    final encodedBody = body != null ? jsonEncode(body) : null;
    return _send(() => _client.delete(uri, headers: _buildHeaders(extraHeaders: headers), body: encodedBody));
  }

  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final fullUrl = '$baseUrl$cleanEndpoint';
    final uri = Uri.parse(fullUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
    }
    return uri;
  }

  Future<dynamic> _send(Future<http.Response> Function() requestFn) async {
    try {
      final response = await requestFn().timeout(timeout);
      return _handleResponse(response);
    } on SocketException catch (e) {
      throw ApiException(message: 'No internet connection or server unreachable: ${e.message}');
    } on TimeoutException {
      throw const ApiException(message: 'Connection timed out. Please try again.');
    } on FormatException {
      throw const ApiException(message: 'Invalid response format received from server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Unexpected network error: $e');
    }
  }

  dynamic _handleResponse(http.Response response) {
    dynamic decodedBody;
    if (response.body.isNotEmpty) {
      try {
        decodedBody = jsonDecode(response.body);
      } catch (_) {
        decodedBody = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodedBody;
    }

    final errorMessage = (decodedBody is Map && decodedBody['message'] != null)
        ? decodedBody['message'].toString()
        : 'Request failed with status code ${response.statusCode}';

    throw ApiException(
      message: errorMessage,
      statusCode: response.statusCode,
      data: decodedBody,
    );
  }
}

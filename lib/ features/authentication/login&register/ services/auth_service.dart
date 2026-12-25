import '../../../../ core/ network/api_client.dart';
import '../../../../ core/ network/api_endpoints.dart';
import '../../../../ core/storage/token_storage.dart';

class AuthService {
  const AuthService({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _endpoints = endpoints,
        _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;
  final TokenStorage _tokenStorage;

  Future<Map<String, dynamic>> login(Map<String, dynamic> credentials) async {
    final response = await _apiClient.post(
      _endpoints.path(ApiEndpoints.login),
      body: credentials,
    );
    final payload = _asMap(response);
    final data = payload['data'] is Map
        ? Map<String, dynamic>.from(payload['data'] as Map)
        : payload;
    final token = data['token'] ?? data['access_token'];
    if (token is String && token.isNotEmpty) {
      await _tokenStorage.saveToken(token);
    }
    return payload;
  }

  Future<Map<String, dynamic>> register(
    Map<String, dynamic> registration,
  ) async {
    final response = await _apiClient.post(
      _endpoints.path(ApiEndpoints.register),
      body: registration,
    );
    return _asMap(response);
  }

  Future<Map<String, dynamic>> currentUser() async {
    final response = await _apiClient.get(
      _endpoints.path(ApiEndpoints.currentUser),
      authenticated: true,
    );
    return _asMap(response);
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(
        _endpoints.path(ApiEndpoints.logout),
        authenticated: true,
      );
    } finally {
      await _tokenStorage.clearToken();
    }
  }

  Map<String, dynamic> _asMap(dynamic response) {
    if (response is Map<String, dynamic>) return response;
    if (response is Map) return Map<String, dynamic>.from(response);
    throw const FormatException('Expected a JSON object from the API.');
  }
}

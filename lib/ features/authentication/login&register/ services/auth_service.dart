import '../../../../ core/ network/api_client.dart';
import '../../../../ core/ network/api_configuration.dart';
import '../../../../ core/ network/api_endpoints.dart';
import '../../../../ core/storage/token_storage.dart';
import '../models/user.dart';

enum LoginIdentifierType { phone, email }

enum AuthAccountType { borrower, administrator }

class AuthSession {
  const AuthSession({
    required this.user,
    required this.accessToken,
    required this.tokenType,
  });

  final User user;
  final String accessToken;
  final String tokenType;
}

class AuthService {
  const AuthService({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _endpoints = endpoints,
        _tokenStorage = tokenStorage;

  static AuthService? fromConfiguration({TokenStorage? tokenStorage}) {
    final baseUri = ApiConfiguration.baseUri;
    if (baseUri == null) return null;

    final storage = tokenStorage ?? TokenStorage();
    return AuthService(
      apiClient: ApiClient(baseUri: baseUri, tokenStorage: storage),
      endpoints: ApiConfiguration.endpoints,
      tokenStorage: storage,
    );
  }

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;
  final TokenStorage _tokenStorage;

  /// يختار مسار دخول المدير أو المستعير، ثم يحفظ الرمز بعد التحقق من الاستجابة.
  Future<AuthSession> login({
    required String identifier,
    required String password,
    required LoginIdentifierType identifierType,
    required AuthAccountType accountType,
  }) async {
    final endpoint = accountType == AuthAccountType.administrator
        ? ApiEndpoints.adminLogin
        : ApiEndpoints.login;
    final response = await _apiClient.post(
      _endpoints.path(endpoint),
      body: {
        'type': identifierType.name,
        'phone_or_email': identifier.trim(),
        'password': password,
      },
    );

    return _sessionFromResponse(response,
        AuthAccountType.administrator == accountType ? 'admin' : 'reader');
  }

  Future<AuthSession> register({
    required String name,
    required String identifier,
    required LoginIdentifierType identifierType,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _apiClient.post(
      _endpoints.path(ApiEndpoints.register),
      body: {
        'name': name.trim(),
        'type': identifierType.name,
        'phone_or_email': identifier.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return _sessionFromResponse(response, 'reader');
  }

  /// يتحقق من شكل جلسة الخادم ودور الحساب قبل حفظ رمز الدخول.
  Future<AuthSession> _sessionFromResponse(
    dynamic response,
    String expectedRole,
  ) async {
    final payload = _asMap(response);
    final data = _asMap(payload['data']);
    final rawUser = _asMap(data['user']);
    final token = data['access_token'];
    if (token is! String || token.trim().isEmpty) {
      throw const FormatException(
        'The login response did not include an access token.',
      );
    }

    final user = User.fromJson(rawUser);
    if (user.id == 0 || user.role != expectedRole) {
      throw const FormatException(
        'The login response did not include the expected account profile.',
      );
    }

    await _tokenStorage.saveToken(token);
    return AuthSession(
      user: user,
      accessToken: token,
      tokenType: (data['token_type'] ?? 'Bearer').toString(),
    );
  }

  /// يجلب هوية صاحب الرمز المحفوظ لاستخدامها في استعادة الجلسة.
  Future<User> currentUser() async {
    final response = await _apiClient.get(
      _endpoints.path(ApiEndpoints.currentUser),
      authenticated: true,
    );
    final payload = _asMap(response);
    final user = User.fromJson(_asMap(payload['data']));
    if (user.id == 0 || (user.role != 'reader' && user.role != 'admin')) {
      throw const FormatException(
        'The current-user response did not include a valid account profile.',
      );
    }
    return user;
  }

  /// يطلب إنهاء الجلسة من الخادم ويمسح الرمز محلياً حتى عند فشل الطلب.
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

  void close() => _apiClient.close();

  Map<String, dynamic> _asMap(dynamic response) {
    if (response is Map<String, dynamic>) return response;
    if (response is Map) return Map<String, dynamic>.from(response);
    throw const FormatException('Expected a JSON object from the API.');
  }
}

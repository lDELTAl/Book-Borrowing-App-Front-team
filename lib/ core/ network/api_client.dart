import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/token_storage.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.details,
  });

  final String message;
  final int? statusCode;
  final Object? details;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Generic JSON HTTP client. Supply the server URL and routes when the Laravel
/// API contract is known; endpoint paths are resolved relative to [baseUri].
class ApiClient {
  ApiClient({
    required this.baseUri,
    required this.tokenStorage,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client();

  final Uri baseUri;
  final TokenStorage tokenStorage;
  final Duration timeout;
  final http.Client _client;

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = false,
  }) =>
      request(
        'GET',
        path,
        query: query,
        authenticated: authenticated,
      );

  Future<dynamic> post(
    String path, {
    Object? body,
    bool authenticated = false,
  }) =>
      request(
        'POST',
        path,
        body: body,
        authenticated: authenticated,
      );

  Future<dynamic> put(
    String path, {
    Object? body,
    bool authenticated = false,
  }) =>
      request(
        'PUT',
        path,
        body: body,
        authenticated: authenticated,
      );

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = false,
  }) =>
      request(
        'PATCH',
        path,
        body: body,
        authenticated: authenticated,
      );

  Future<dynamic> delete(
    String path, {
    Object? body,
    bool authenticated = false,
  }) =>
      request(
        'DELETE',
        path,
        body: body,
        authenticated: authenticated,
      );

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool authenticated = false,
  }) async {
    final normalizedBase = baseUri.path.endsWith('/')
        ? baseUri
        : baseUri.replace(path: '${baseUri.path}/');
    final relativePath = path.startsWith('/') ? path.substring(1) : path;
    final uri =
        normalizedBase.resolve(relativePath).replace(queryParameters: query);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json; charset=utf-8',
    };

    if (authenticated) {
      final token = await tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('Authentication token is missing.');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      final response = await _client
          .send(
            http.Request(method, uri)
              ..headers.addAll(headers)
              ..body = body == null ? '' : jsonEncode(body),
          )
          .timeout(timeout);
      final streamedResponse =
          await http.Response.fromStream(response).timeout(timeout);
      final payload = _decodeBody(streamedResponse.body);

      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300) {
        throw ApiException(
          _errorMessage(payload, streamedResponse.statusCode),
          statusCode: streamedResponse.statusCode,
          details: payload,
        );
      }
      return payload;
    } on ApiException {
      rethrow;
    } on http.ClientException catch (error) {
      throw ApiException('Could not connect to the server: ${error.message}');
    } on TimeoutException {
      throw const ApiException('The request timed out. Please try again.');
    } on FormatException catch (error) {
      throw ApiException('The server returned invalid JSON: ${error.message}');
    } on Exception catch (error) {
      if (error is ApiException) rethrow;
      throw ApiException('The request failed: $error');
    }
  }

  dynamic _decodeBody(String body) {
    if (body.trim().isEmpty) return null;
    return jsonDecode(body);
  }

  String _errorMessage(dynamic payload, int statusCode) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message'] ?? payload['error'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    return 'The server returned status code $statusCode.';
  }

  void close() => _client.close();
}

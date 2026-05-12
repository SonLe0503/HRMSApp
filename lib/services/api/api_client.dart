import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../constants/api_config.dart';
import '../auth/auth_storage.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({http.Client? client, AuthStorage? authStorage})
    : _client = client ?? http.Client(),
      _authStorage = authStorage ?? AuthStorage();

  final http.Client _client;
  final AuthStorage _authStorage;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = true,
  }) {
    return _send(
      'GET',
      path,
      queryParameters: queryParameters,
      authenticated: authenticated,
    );
  }

  Future<dynamic> post(String path, {Object? body, bool authenticated = true}) {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool authenticated = true,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}$path',
    ).replace(queryParameters: queryParameters);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = await _authStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    final response = switch (method) {
      'GET' => await _client.get(uri, headers: headers),
      'POST' => await _client.post(
        uri,
        headers: headers,
        body: body == null ? null : jsonEncode(body),
      ),
      _ => throw UnsupportedError('Unsupported method $method'),
    };

    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);

    // Debug log
    print('API Response Status: ${response.statusCode}');
    print('API Response Body: ${response.body}');
    print('API Response Headers: ${response.headers}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded is Map<String, dynamic>
        ? decoded['message']?.toString() ?? decoded['title']?.toString() ?? jsonEncode(decoded)
        : response.body;

    throw ApiException(
      message ?? 'Request failed',
      statusCode: response.statusCode,
    );
  }
}

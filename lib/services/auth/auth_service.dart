import 'dart:developer';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import 'auth_storage.dart';
import 'auth_user.dart';

class AuthService {
  AuthService({ApiClient? apiClient, AuthStorage? authStorage})
    : _apiClient = apiClient ?? ApiClient(authStorage: authStorage),
      _authStorage = authStorage ?? AuthStorage();

  final ApiClient _apiClient;
  final AuthStorage _authStorage;

  Future<AuthUser> login({
    required String login,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/Auth/login',
      authenticated: false,
      body: {'Username': login, 'password': password},
    );

    log('Login response: $response', name: 'auth_service');
    
    final token = _extractToken(response);
    if (token == null || token.isEmpty) {
      throw const ApiException('Login response does not include token');
    }

    await _authStorage.saveAccessToken(token);

    return AuthUser.fromToken(token);
  }

  Future<void> logout() => _authStorage.clear();

  Future<AuthUser?> currentUser() async {
    final token = await _authStorage.readAccessToken();
    if (token == null || token.isEmpty) return null;
    return AuthUser.fromToken(token);
  }

  String? _extractToken(dynamic response) {
    log('_extractToken called with response type: ${response.runtimeType}', name: 'auth_service');
    
    if (response is! Map<String, dynamic>) {
      log('Response is not a Map, returning null', name: 'auth_service');
      return null;
    }

    final directToken = response['token']?.toString();
    if (directToken != null && directToken.isNotEmpty) {
      log('Found token in response["token"]', name: 'auth_service');
      return directToken;
    }

    final data = response['data'];
    log('response["data"]: $data', name: 'auth_service');
    
    if (data is Map<String, dynamic>) {
      final tokenFromData = data['token']?.toString();
      if (tokenFromData != null && tokenFromData.isNotEmpty) {
        log('Found token in response["data"]["token"]', name: 'auth_service');
        return tokenFromData;
      }
    }

    log('No token found in response', name: 'auth_service');
    return null;
  }
}

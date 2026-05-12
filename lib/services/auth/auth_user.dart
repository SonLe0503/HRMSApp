import 'dart:convert';

class AuthUser {
  const AuthUser({
    required this.accessToken,
    required this.role,
    required this.userId,
    required this.userName,
    this.employeeId,
    this.expiresTime,
    this.isTopLevel = false,
    this.positionName = '',
  });

  final String accessToken;
  final String role;
  final String userId;
  final String userName;
  final int? employeeId;
  final int? expiresTime;
  final bool isTopLevel;
  final String positionName;

  factory AuthUser.fromToken(String token) {
    final payload = _decodeJwtPayload(token);

    return AuthUser(
      accessToken: token,
      role: payload['role']?.toString() ?? '',
      userId: payload['nameid']?.toString() ?? '',
      userName: payload['unique_name']?.toString() ?? '',
      employeeId: int.tryParse(payload['employeeId']?.toString() ?? ''),
      expiresTime: int.tryParse(payload['exp']?.toString() ?? ''),
      isTopLevel: payload['IsTopLevel']?.toString().toLowerCase() == 'true',
      positionName: payload['PositionName']?.toString() ?? '',
    );
  }

  static Map<String, dynamic> _decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      return {};
    }

    final payload = base64Url.normalize(parts[1]);
    final json = utf8.decode(base64Url.decode(payload));
    final decoded = jsonDecode(json);

    return decoded is Map<String, dynamic> ? decoded : {};
  }
}

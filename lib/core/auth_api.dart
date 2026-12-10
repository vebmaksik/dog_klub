import 'package:dio/dio.dart';
import 'api_exceptions.dart';
import '../models/user.dart';

class AuthResult {
  final String accessToken;
  final String refreshToken;
  final User user;
  final int expiresIn;
  const AuthResult({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.expiresIn,
  });
}

class AuthApi {
  final Dio _dio;
  AuthApi(this._dio);

  Future<AuthResult> login(String username, String password) => guard(() async {
        final r = await _dio.post('/auth/login', data: {
          'username': username,
          'password': password,
        });
        final data = r.data as Map<String, dynamic>;
        return AuthResult(
          accessToken: data['accessToken'] as String? ?? '',
          refreshToken: data['refreshToken'] as String? ?? '',
          user: User.fromJson(data['user'] as Map<String, dynamic>),
          expiresIn: data['expiresIn'] as int? ?? 900,
        );
      });

  Future<User> register({
    required String username,
    required String password,
    required String email,
    required String fullName,
  }) =>
      guard(() async {
        final r = await _dio.post('/auth/register', data: {
          'username': username,
          'password': password,
          'email': email,
          'fullName': fullName,
        });
        return User.fromJson(r.data as Map<String, dynamic>);
      });

  Future<User> me() => guard(() async {
        final r = await _dio.get('/auth/me');
        return User.fromJson(r.data as Map<String, dynamic>);
      });

  Future<AuthResult> refresh(String refreshToken) => guard(() async {
        final r = await _dio.post('/auth/refresh', data: {
          'refreshToken': refreshToken,
        });
        final data = r.data as Map<String, dynamic>;
        return AuthResult(
          accessToken: data['accessToken'] as String? ?? '',
          refreshToken: data['refreshToken'] as String? ?? '',
          user: User.fromJson(data['user'] as Map<String, dynamic>),
          expiresIn: data['expiresIn'] as int? ?? 900,
        );
      });

  Future<void> logout(String? refreshToken) => guard(() async {
        await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
      });
}
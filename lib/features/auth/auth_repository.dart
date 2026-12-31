import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../models/user.dart';

class LoginResult {
  final bool twoFactorRequired;
  final String? twoFactorToken;
  final String? token;
  final User? user;

  LoginResult.twoFactor(this.twoFactorToken)
      : twoFactorRequired = true,
        token = null,
        user = null;

  LoginResult.success(this.token, this.user)
      : twoFactorRequired = false,
        twoFactorToken = null;
}

class AuthRepository {
  final ApiClient _client;
  AuthRepository(this._client);

  Future<LoginResult> login(String email, String password) async {
    try {
      final response = await _client.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      final data = response.data['data'] as Map<String, dynamic>;
      if (data['two_factor_required'] == true) {
        return LoginResult.twoFactor(data['two_factor_token'] as String);
      }
      return LoginResult.success(data['token'] as String, User.fromJson(data['user'] as Map<String, dynamic>));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<LoginResult> verifyTwoFactor(String twoFactorToken, String code) async {
    try {
      final response = await _client.dio.post('/auth/2fa/verify', data: {
        'two_factor_token': twoFactorToken,
        'code': code,
      });
      final data = response.data['data'] as Map<String, dynamic>;
      return LoginResult.success(data['token'] as String, User.fromJson(data['user'] as Map<String, dynamic>));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _client.dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _client.dio.post('/auth/reset-password', data: {
        'token': token,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<User> me() async {
    try {
      final response = await _client.dio.get('/auth/me');
      return User.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<User> updateProfile({required String name, required String email}) async {
    try {
      final response = await _client.dio.patch('/auth/profile', data: {
        'name': name,
        'email': email,
      });
      return User.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _client.dio.put('/auth/password', data: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post('/auth/logout');
    } on DioException {
      // Ignore — we're clearing the local token regardless.
    }
  }
}

import 'package:dio/dio.dart';

import 'app_config.dart';
import 'token_storage.dart';

/// Thin wrapper around Dio that injects the Sanctum bearer token on every
/// request and normalizes the base URL/headers expected by the Laravel API.
class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;

  /// Called when the server responds 401 — the stored token is stale/revoked.
  void Function()? onUnauthorized;

  ApiClient(this.tokenStorage)
      : dio = Dio(BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          headers: const {
            'Accept': 'application/json',
          },
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.readToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    ));
  }
}

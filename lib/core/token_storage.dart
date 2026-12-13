import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the Sanctum personal access token across app restarts.
///
/// Every call is given a hard timeout: flutter_secure_storage's first read
/// after a fresh install is known to hang indefinitely on some Android
/// devices (the platform channel blocks on Android Keystore key generation).
/// Without a timeout here, that single hung call freezes the whole app on
/// the splash screen forever — callers treat a timeout the same as "no
/// value"/"best effort", never as a fatal error.
class TokenStorage {
  static const _tokenKey = 'swasti_auth_token';
  static const _timeout = Duration(seconds: 5);
  final _storage = const FlutterSecureStorage();

  Future<String?> readToken() async {
    try {
      return await _storage.read(key: _tokenKey).timeout(_timeout);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: _tokenKey, value: token).timeout(_timeout);
    } catch (_) {
      // Best effort — the token will simply need to be re-entered next launch.
    }
  }

  Future<void> clearToken() async {
    try {
      await _storage.delete(key: _tokenKey).timeout(_timeout);
    } catch (_) {
      // Best effort — nothing meaningful to recover from here.
    }
  }
}

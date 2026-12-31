import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_exception.dart';
import '../../core/token_storage.dart';
import '../../models/user.dart';
import 'auth_repository.dart';

enum AuthStatus { unknown, authenticating, twoFactorRequired, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? twoFactorToken;
  final String? error;

  const AuthState({required this.status, this.user, this.twoFactorToken, this.error});

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  AuthState copyWith({AuthStatus? status, User? user, String? twoFactorToken, String? error}) => AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        twoFactorToken: twoFactorToken ?? this.twoFactorToken,
        error: error,
      );
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final TokenStorage _tokenStorage;

  AuthController(this._repository, this._tokenStorage) : super(const AuthState.unknown()) {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    // TokenStorage never hangs or throws — a failed/timed-out read just
    // comes back as null, same as "no session saved".
    final token = await _tokenStorage.readToken();
    if (token == null) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }
    try {
      final user = await _repository.me();
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await _tokenStorage.clearToken();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.authenticating, error: null);
    try {
      final result = await _repository.login(email, password);
      if (result.twoFactorRequired) {
        state = state.copyWith(status: AuthStatus.twoFactorRequired, twoFactorToken: result.twoFactorToken);
        return;
      }
      await _tokenStorage.saveToken(result.token!);
      state = state.copyWith(status: AuthStatus.authenticated, user: result.user);
    } on ApiException catch (e) {
      state = state.copyWith(status: AuthStatus.unauthenticated, error: e.firstErrorOrMessage);
    }
  }

  Future<void> verifyTwoFactor(String code) async {
    final token = state.twoFactorToken;
    if (token == null) return;
    state = state.copyWith(status: AuthStatus.authenticating, error: null);
    try {
      final result = await _repository.verifyTwoFactor(token, code);
      await _tokenStorage.saveToken(result.token!);
      state = state.copyWith(status: AuthStatus.authenticated, user: result.user);
    } on ApiException catch (e) {
      state = state.copyWith(status: AuthStatus.twoFactorRequired, error: e.firstErrorOrMessage);
    }
  }

  Future<void> forgotPassword(String email) => _repository.forgotPassword(email);

  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) =>
      _repository.resetPassword(
        token: token,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

  Future<void> updateProfile({required String name, required String email}) async {
    final updated = await _repository.updateProfile(name: name, email: email);
    state = state.copyWith(user: updated);
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) =>
      _repository.updatePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

  Future<void> logout() async {
    await _repository.logout();
    await _tokenStorage.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void handleUnauthorized() {
    if (state.status != AuthStatus.authenticated) return;
    _tokenStorage.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated, error: 'Your session expired. Please log in again.');
  }
}

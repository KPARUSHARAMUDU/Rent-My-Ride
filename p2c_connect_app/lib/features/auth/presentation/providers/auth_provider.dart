import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';
import '../data/models/user_model.dart';

enum AuthStateStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStateStatus status;
  final UserModel? user;
  final String? error;

  AuthState({this.status = AuthStateStatus.initial, this.user, this.error});
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(AuthState()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = AuthState(status: AuthStateStatus.loading);
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        // Here we could fetch the user profile if the API provides it.
        // For now we just mark authenticated.
        state = AuthState(status: AuthStateStatus.authenticated);
      } else {
        state = AuthState(status: AuthStateStatus.unauthenticated);
      }
    } catch (e) {
      state = AuthState(status: AuthStateStatus.error, error: e.toString());
    }
  }

  Future<void> login(String phone, String password) async {
    state = AuthState(status: AuthStateStatus.loading);
    try {
      final response = await _authService.login(phone, password);
      state = AuthState(status: AuthStateStatus.authenticated, user: response.user);
    } catch (e) {
      state = AuthState(status: AuthStateStatus.error, error: e.toString());
    }
  }

  Future<void> register(Map<String, dynamic> data) async {
    state = AuthState(status: AuthStateStatus.loading);
    try {
      final response = await _authService.register(data);
      state = AuthState(status: AuthStateStatus.authenticated, user: response.user);
    } catch (e) {
      state = AuthState(status: AuthStateStatus.error, error: e.toString());
    }
  }

  Future<void> logout() async {
    state = AuthState(status: AuthStateStatus.loading);
    try {
      await _authService.logout();
      state = AuthState(status: AuthStateStatus.unauthenticated);
    } catch (e) {
      state = AuthState(status: AuthStateStatus.error, error: e.toString());
    }
  }
}

final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});

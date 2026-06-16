
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

// ── Auth state ────────────────────────────────────────────
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) =>
      AuthState(
        user:      clearUser  ? null : user ?? this.user,
        isLoading: isLoading  ?? this.isLoading,
        error:     clearError ? null : error ?? this.error,
      );
}

// ── Auth notifier ─────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  // Restore session on app start
  Future<void> restoreSession() async {
    state = state.copyWith(isLoading: true);
    final user = await AuthService.restoreSession();
    if (user != null) {
      SocketService.connect();
    }
    state = AuthState(user: user, isLoading: false);
  }

  // Register
  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final res = await AuthService.register(
      fullName: fullName,
      email:    email,
      phone:    phone,
      password: password,
    );
    if (res.success) {
      SocketService.connect();
      state = AuthState(user: res.data, isLoading: false);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final res = await AuthService.login(email: email, password: password);
    if (res.success) {
      SocketService.connect();
      state = AuthState(user: res.data, isLoading: false);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  // Logout
  Future<void> logout() async {
    SocketService.disconnect();
    await AuthService.logout();
    state = const AuthState();
  }

  // Update profile
  Future<bool> updateProfile({String? fullName, String? phone}) async {
    state = state.copyWith(isLoading: true);
    final res = await AuthService.updateProfile(
      fullName: fullName,
      phone:    phone,
    );
    if (res.success) {
      state = AuthState(user: res.data, isLoading: false);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  void clearError() => state = state.copyWith(clearError: true);
}

// ── Providers ─────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

final currentUserProvider = Provider<UserModel?>(
  (ref) => ref.watch(authProvider).user,
);

final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authProvider).isAuthenticated,
);
DART
echo "auth_provider done"

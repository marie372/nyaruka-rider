import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'api_service.dart';

class AuthService {
  static const _tokenKey = 'nyaruka_token';
  static const _userKey  = 'nyaruka_user';

  // ── Register ──────────────────────────────────────────
  static Future<ApiResponse<UserModel>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await ApiService.post('/auth/register', {
      'full_name': fullName,
      'email':     email,
      'phone':     phone,
      'password':  password,
    });

    if (!res.success) return ApiResponse.fail(res.error!);

    final token = res.data!['token'];
    final user  = UserModel.fromJson(res.data!['user']);

    await _saveSession(token, user);
    return ApiResponse.ok(user);
  }

  // ── Login ─────────────────────────────────────────────
  static Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post('/auth/login', {
      'email':    email,
      'password': password,
    });

    if (!res.success) return ApiResponse.fail(res.error!);

    final token = res.data!['token'];
    final user  = UserModel.fromJson(res.data!['user']);

    await _saveSession(token, user);
    return ApiResponse.ok(user);
  }

  // ── Get current user from API ─────────────────────────
  static Future<ApiResponse<UserModel>> getMe() async {
    final res = await ApiService.get('/auth/me');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(UserModel.fromJson(res.data!));
  }

  // ── Update profile ────────────────────────────────────
  static Future<ApiResponse<UserModel>> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    final res = await ApiService.patch('/auth/me', {
      if (fullName != null) 'full_name': fullName,
      if (phone != null)    'phone':     phone,
    });
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(UserModel.fromJson(res.data!));
  }

  // ── Change password ───────────────────────────────────
  static Future<ApiResponse<String>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await ApiService.post('/auth/change-password', {
      'current_password': currentPassword,
      'new_password':     newPassword,
    });
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(res.data!['message']);
  }

  // ── Logout ────────────────────────────────────────────
  static Future<void> logout() async {
    ApiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // ── Restore session from storage ──────────────────────
  static Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) return null;

    ApiService.setToken(token);

    // Verify token is still valid
    final res = await getMe();
    if (!res.success) {
      await logout();
      return null;
    }
    return res.data;
  }

  // ── Save session to SharedPreferences ─────────────────
  static Future<void> _saveSession(String token, UserModel user) async {
    ApiService.setToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // ── Search Nyaruka users (gifted ride) ────────────────
  static Future<ApiResponse<List<UserModel>>> searchUsers(String query) async {
    final res = await ApiService.getList('/drivers/search-user?q=$query');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(
      res.data!.map((u) => UserModel.fromJson(u)).toList(),
    );
  }
}
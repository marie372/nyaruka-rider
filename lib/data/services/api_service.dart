import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Base HTTP client — handles JWT, errors, and JSON parsing
class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:3000/api';
  // Use 10.0.2.2 for Android emulator → maps to localhost on host machine
  // For physical device: use your PC's local IP e.g. http://192.168.x.x:3000/api

  static String? _token;

  static void setToken(String token) => _token = token;
  static void clearToken() => _token = null;
  static String? get token => _token;
  static bool get isAuthenticated => _token != null;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // ── GET ───────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> get(String path) async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl$path'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      return _handle(res);
    } catch (e) {
      return ApiResponse.fail(_networkError(e));
    }
  }

  // ── POST ──────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _handle(res);
    } catch (e) {
      return ApiResponse.fail(_networkError(e));
    }
  }

  // ── PATCH ─────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> patch(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$_baseUrl$path'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _handle(res);
    } catch (e) {
      return ApiResponse.fail(_networkError(e));
    }
  }

  // ── GET list ──────────────────────────────────────────
  static Future<ApiResponse<List<dynamic>>> getList(String path) async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl$path'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body);
        return ApiResponse.ok(data is List ? data : [data]);
      }
      final err = jsonDecode(res.body);
      return ApiResponse.fail(err['error'] ?? 'Request failed');
    } catch (e) {
      return ApiResponse.fail(_networkError(e));
    }
  }

  // ── Response handler ──────────────────────────────────
  static ApiResponse<Map<String, dynamic>> _handle(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return ApiResponse.ok(body is Map<String, dynamic> ? body : {'data': body});
      }
      if (res.statusCode == 401) {
        clearToken();
        return ApiResponse.fail('Session expired. Please login again.');
      }
      return ApiResponse.fail(
          (body is Map ? body['error'] : null) ?? 'Request failed');
    } catch (_) {
      return ApiResponse.fail('Invalid server response');
    }
  }

  static String _networkError(Object e) {
    if (e.toString().contains('SocketException') ||
        e.toString().contains('Connection refused')) {
      return 'Cannot connect to server. Check your connection.';
    }
    if (e.toString().contains('TimeoutException')) {
      return 'Request timed out. Try again.';
    }
    return 'Network error: $e';
  }
}
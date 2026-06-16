import '../models/models.dart';
import 'api_service.dart';

class NotificationService {

  // ── Get all notifications ─────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> getNotifications() async {
    final res = await ApiService.get('/notifications');
    if (!res.success) return ApiResponse.fail(res.error!);
    final notifs = (res.data!['notifications'] as List)
        .map((n) => NotificationModel.fromJson(n))
        .toList();
    return ApiResponse.ok({
      'notifications': notifs,
      'unread_count':  res.data!['unread_count'],
    });
  }

  // ── Mark one as read ──────────────────────────────────
  static Future<void> markRead(String notifId) async {
    await ApiService.patch('/notifications/$notifId/read', {});
  }

  // ── Mark all as read ──────────────────────────────────
  static Future<void> markAllRead() async {
    await ApiService.patch('/notifications/read-all', {});
  }
}
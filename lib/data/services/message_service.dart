import '../models/models.dart';
import 'api_service.dart';

class MessageService {

  // ── Get all messages for a trip ───────────────────────
  static Future<ApiResponse<List<MessageModel>>> getMessages(
      String tripId) async {
    final res = await ApiService.getList('/messages/$tripId');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(
      res.data!.map((m) => MessageModel.fromJson(m)).toList(),
    );
  }

  // ── Send a message via REST (fallback if socket fails) ─
  static Future<ApiResponse<MessageModel>> sendMessage({
    required String tripId,
    required String text,
  }) async {
    final res = await ApiService.post('/messages/$tripId', {'text': text});
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(MessageModel.fromJson(res.data!));
  }
}
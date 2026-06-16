class MessageModel {
  final String id;
  final String tripId;
  final String senderId;
  final String? senderName;
  final String? senderRole;
  final String text;
  final bool isRead;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.tripId,
    required this.senderId,
    this.senderName,
    this.senderRole,
    required this.text,
    required this.isRead,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> j) => MessageModel(
        id:         j['id'],
        tripId:     j['trip_id'],
        senderId:   j['sender_id'],
        senderName: j['sender_name'],
        senderRole: j['sender_role'],
        text:       j['text'],
        isRead:     j['is_read'] ?? false,
        createdAt:  DateTime.parse(j['created_at']),
      );

  String get timeLabel {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool isFromDriver(String currentUserId) => senderId != currentUserId;
}
class NotificationModel {
  final String id;
  final String userId;
  final String? tripId;
  final String type; // trip | gift | promo | system | payment
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    this.tripId,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) =>
      NotificationModel(
        id:        j['id'],
        userId:    j['user_id'],
        tripId:    j['trip_id'],
        type:      j['type'] ?? 'system',
        title:     j['title'],
        body:      j['body'],
        isRead:    j['is_read'] ?? false,
        createdAt: DateTime.parse(j['created_at']),
      );

  String get timeLabel {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    if (diff.inMinutes < 1)  return 'Just now';
    if (diff.inHours < 1)    return '${diff.inMinutes}m ago';
    if (diff.inDays < 1)     return '${diff.inHours}h ago';
    if (diff.inDays < 7)     return '${diff.inDays}d ago';
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '${createdAt.day}/${createdAt.month} $h:$m';
  }
}
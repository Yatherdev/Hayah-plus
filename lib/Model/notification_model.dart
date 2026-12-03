/// نموذج بيانات الإشعار
class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // 'donation_request', 'donation_accepted', 'donation_update', 'info', 'system'
  final String? requestId;
  final bool isRead;
  final DateTime createdAt;
  final String? payload; // JSON payload للتنقل

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.requestId,
    required this.isRead,
    required this.createdAt,
    this.payload,
  });

  /// إنشاء من Map (من Supabase)
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      type: map['type'] as String,
      requestId: map['request_id'] as String?,
      isRead: (map['is_read'] as bool?) ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      payload: map['payload'] as String?,
    );
  }

  /// تحويل إلى Map (لـ Supabase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'request_id': requestId,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'payload': payload,
    };
  }

  /// نسخة مع تحديث isRead
  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    String? type,
    String? requestId,
    bool? isRead,
    DateTime? createdAt,
    String? payload,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      requestId: requestId ?? this.requestId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      payload: payload ?? this.payload,
    );
  }

  /// التحقق من نوع الإشعار
  bool get isDonationRequest => type == 'donation_request';
  bool get isDonationAccepted => type == 'donation_accepted';
  bool get isDonationUpdate => type == 'donation_update';
  bool get isInfo => type == 'info';
  bool get isSystem => type == 'system';
}

class NotificationModel {
  final String id;
  final String organizationId;
  final String userId;
  final String? complaintId;
  final NotificationType type;
  final NotificationChannel channel;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? sentAt;
  final DateTime? readAt;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.organizationId,
    required this.userId,
    this.complaintId,
    required this.type,
    required this.channel,
    required this.title,
    required this.body,
    this.isRead = false,
    this.sentAt,
    this.readAt,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: id,
      organizationId: map['organizationId'] ?? '',
      userId: map['userId'] ?? '',
      complaintId: map['complaintId'],
      type: NotificationType.fromString(map['type'] ?? 'system'),
      channel: NotificationChannel.fromString(map['channel'] ?? 'inApp'),
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      isRead: map['isRead'] ?? false,
      sentAt: map['sentAt'] != null ? DateTime.parse(map['sentAt']) : null,
      readAt: map['readAt'] != null ? DateTime.parse(map['readAt']) : null,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'organizationId': organizationId,
      'userId': userId,
      'complaintId': complaintId,
      'type': type.toShortString(),
      'channel': channel.toShortString(),
      'title': title,
      'body': body,
      'isRead': isRead,
      'sentAt': sentAt?.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  NotificationModel copyWith({bool? isRead, DateTime? readAt}) {
    return NotificationModel(
      id: id,
      organizationId: organizationId,
      userId: userId,
      complaintId: complaintId,
      type: type,
      channel: channel,
      title: title,
      body: body,
      isRead: isRead ?? this.isRead,
      sentAt: sentAt,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }
}

// ── Notification Type Enum ────────────────────────────────────
enum NotificationType {
  complaintAssigned,
  statusChanged,
  newComment,
  slaBreach,
  escalation,
  resolution,
  system;

  static NotificationType fromString(String type) {
    switch (type) {
      case 'complaintAssigned':
        return NotificationType.complaintAssigned;
      case 'statusChanged':
        return NotificationType.statusChanged;
      case 'newComment':
        return NotificationType.newComment;
      case 'slaBreach':
        return NotificationType.slaBreach;
      case 'escalation':
        return NotificationType.escalation;
      case 'resolution':
        return NotificationType.resolution;
      default:
        return NotificationType.system;
    }
  }

  String toShortString() {
    switch (this) {
      case NotificationType.complaintAssigned:
        return 'complaintAssigned';
      case NotificationType.statusChanged:
        return 'statusChanged';
      case NotificationType.newComment:
        return 'newComment';
      case NotificationType.slaBreach:
        return 'slaBreach';
      case NotificationType.escalation:
        return 'escalation';
      case NotificationType.resolution:
        return 'resolution';
      case NotificationType.system:
        return 'system';
    }
  }
}

// ── Notification Channel Enum ─────────────────────────────────
enum NotificationChannel {
  inApp,
  email,
  sms,
  push;

  static NotificationChannel fromString(String channel) {
    switch (channel) {
      case 'inApp':
        return NotificationChannel.inApp;
      case 'email':
        return NotificationChannel.email;
      case 'sms':
        return NotificationChannel.sms;
      case 'push':
        return NotificationChannel.push;
      default:
        return NotificationChannel.inApp;
    }
  }

  String toShortString() {
    switch (this) {
      case NotificationChannel.inApp:
        return 'inApp';
      case NotificationChannel.email:
        return 'email';
      case NotificationChannel.sms:
        return 'sms';
      case NotificationChannel.push:
        return 'push';
    }
  }
}
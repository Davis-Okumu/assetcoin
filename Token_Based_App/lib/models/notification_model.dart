// ============================================
// FILE: models/notification_model.dart
// ========================================
class NotificationModel {
  final int? id;
  final int userId;
  final NotificationType type;
  final String message;
  final NotificationStatus status;
  final DateTime createdAt;

  NotificationModel({
    this.id,
    required this.userId,
    required this.type,
    required this.message,
    this.status = NotificationStatus.newStatus,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int?,
      userId: json['userId'] as int,
      type: NotificationType.fromString(json['type'] as String),
      message: json['message'] as String,
      status: NotificationStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'type': type.value,
      'message': message,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    int? id,
    int? userId,
    NotificationType? type,
    String? message,
    NotificationStatus? status,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  NotificationModel markAsViewed() {
    return copyWith(status: NotificationStatus.viewed);
  }

  bool get isNew => status == NotificationStatus.newStatus;
  bool get isViewed => status == NotificationStatus.viewed;

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }
}

enum NotificationType {
  system('system'),
  trading('trading'),
  wallet('wallet');

  final String value;
  const NotificationType(this.value);

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => NotificationType.system,
    );
  }

  String get displayName {
    switch (this) {
      case NotificationType.system:
        return 'System';
      case NotificationType.trading:
        return 'Trading';
      case NotificationType.wallet:
        return 'Wallet';
    }
  }

  String get icon {
    switch (this) {
      case NotificationType.system:
        return '⚙️';
      case NotificationType.trading:
        return '💱';
      case NotificationType.wallet:
        return '💰';
    }
  }
}

enum NotificationStatus {
  newStatus('new'),
  viewed('viewed');

  final String value;
  const NotificationStatus(this.value);

  static NotificationStatus fromString(String value) {
    return NotificationStatus.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => NotificationStatus.newStatus,
    );
  }
}

class NotificationPreferences {
  final bool emailEnabled;
  final bool smsEnabled;
  final bool inAppEnabled;
  final Set<NotificationType> enabledTypes;

  NotificationPreferences({
    this.emailEnabled = true,
    this.smsEnabled = true,
    this.inAppEnabled = true,
    Set<NotificationType>? enabledTypes,
  }) : enabledTypes = enabledTypes ?? NotificationType.values.toSet();

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      emailEnabled: json['emailEnabled'] as bool? ?? true,
      smsEnabled: json['smsEnabled'] as bool? ?? true,
      inAppEnabled: json['inAppEnabled'] as bool? ?? true,
      enabledTypes:
          (json['enabledTypes'] as List<dynamic>?)
              ?.map((e) => NotificationType.fromString(e as String))
              .toSet() ??
          NotificationType.values.toSet(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emailEnabled': emailEnabled,
      'smsEnabled': smsEnabled,
      'inAppEnabled': inAppEnabled,
      'enabledTypes': enabledTypes.map((e) => e.value).toList(),
    };
  }

  bool shouldNotify(NotificationType type) {
    return enabledTypes.contains(type) && inAppEnabled;
  }
}

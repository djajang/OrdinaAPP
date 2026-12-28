enum NotificationCategory { todo, finance }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.category,
    this.isRead = false,
    this.iconKey = 'alarm',
    this.targetId,
  });

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final NotificationCategory category;
  final bool isRead;
  final String iconKey;
  final String? targetId;

  AppNotification copyWith({
    bool? isRead,
  }) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timestamp: timestamp,
      category: category,
      isRead: isRead ?? this.isRead,
      iconKey: iconKey,
      targetId: targetId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timestamp': timestamp.toIso8601String(),
        'category': category.name,
        'isRead': isRead,
        'iconKey': iconKey,
        'targetId': targetId,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? 'notif_0',
      title: json['title'] as String? ?? 'Notifikasi',
      body: json['body'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      category: NotificationCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => NotificationCategory.todo,
      ),
      isRead: json['isRead'] as bool? ?? false,
      iconKey: json['iconKey'] as String? ?? 'alarm',
      targetId: json['targetId'] as String?,
    );
  }
}

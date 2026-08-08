class NotificationModel {
  final String id;
  final String title;
  final String description;
  final String timestamp;
  final String thumbnailUrl;
  final String type; // 'new_release', 'trending', 'recommendation'
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.thumbnailUrl,
    required this.type,
    this.isRead = false,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      description: description,
      timestamp: timestamp,
      thumbnailUrl: thumbnailUrl,
      type: type,
      isRead: isRead ?? this.isRead,
    );
  }
}

class AppNotification {
  final int id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final int? senderId;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.isRead = false,
    required this.createdAt,
    this.senderId,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['title'] ?? json['titre'] ?? '',
      body: json['body'] ?? json['message'] ?? json['contenu'] ?? '',
      isRead: json['is_read'] == true || json['lu'] == true,
      createdAt: DateTime.parse(
        json['created_at'] ?? json['date'] ?? DateTime.now().toIso8601String(),
      ),
      senderId: json['sender_id'] ?? json['user_id'],
    );
  }
}

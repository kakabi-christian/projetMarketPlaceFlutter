class Report {
  final int id;
  final int userId;
  final int? postId;
  final int? artisanId;
  final String reason;
  final String status;
  final DateTime createdAt;

  Report({
    required this.id,
    required this.userId,
    this.postId,
    this.artisanId,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      userId: json['user_id'],
      postId: json['post_id'],
      artisanId: json['artisan_id'],
      reason: json['reason'] ?? json['message'] ?? '',
      status: json['status'] ?? 'PENDING',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'post_id': postId,
    'artisan_id': artisanId,
    'reason': reason,
    'status': status,
    'created_at': createdAt.toIso8601String(),
  };
}

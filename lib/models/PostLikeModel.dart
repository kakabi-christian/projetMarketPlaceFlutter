class PostLike {
  final int id;
  final int postId;
  final int userId;
  final String typeLike;
  final DateTime createdAt;

  PostLike({
    required this.id,
    required this.postId,
    required this.userId,
    required this.typeLike,
    required this.createdAt,
  });

  factory PostLike.fromJson(Map<String, dynamic> json) {
    return PostLike(
      id: json['id'],
      postId: json['post_id'],
      userId: json['user_id'],
      typeLike: json['type_like'] ?? 'LIKE',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
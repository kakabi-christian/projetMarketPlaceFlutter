class Subscription {
  final int id;
  final int subscriberId;
  final int artisanId;

  Subscription({
    required this.id,
    required this.subscriberId,
    required this.artisanId,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'],
      subscriberId: json['subscriber_id'],
      artisanId: json['artisan_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subscriber_id': subscriberId,
    'artisan_id': artisanId,
  };
}

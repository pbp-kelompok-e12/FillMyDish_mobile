class Review {
  const Review({
    required this.id,
    required this.author,
    required this.message,
    required this.rating,
    required this.createdAt,
    required this.isOwner,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'] as int,
    author: json['author'] as String,
    message: json['message'] as String,
    rating: json['rating'] as int,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    isOwner: json['is_owner'] as bool,
  );

  final int id;
  final String author;
  final String message;
  final int rating;
  final DateTime createdAt;
  final bool isOwner;
}

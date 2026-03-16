// lib/models/review.dart
class Review {
  final int id;
  final int rating;
  final String? comment;
  final String userName;
  final String userEmail;
  final int establishmentId;
  final String createdAt; // String pour faciliter le parsing

  Review({
    required this.id,
    required this.rating,
    this.comment,
    required this.userName,
    required this.userEmail,
    required this.establishmentId,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? 0,
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      userName: json['userName'] ?? 'Anonyme',
      userEmail: json['userEmail'] ?? '',
      establishmentId: json['establishmentId'] ?? 0,
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rating': rating,
      'comment': comment,
      'userName': userName,
      'userEmail': userEmail,
      'establishmentId': establishmentId,
      'createdAt': createdAt,
    };
  }
}
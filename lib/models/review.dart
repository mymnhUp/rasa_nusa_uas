
class Review {
  final int reviewId;
  final int recipeId;
  final String text;
  final int rating;
  final String publishTime;
  final bool isCustom;

  const Review({
    this.reviewId = 0,
    required this.recipeId,
    required this.text,
    required this.rating,
    required this.publishTime,
    this.isCustom = false,
  });

  factory Review.fromJson(
      Map<String, dynamic> json, {
        int fallbackId = 0,
      }) {
    return Review(
      reviewId:
      (json['review_id'] as num?)?.toInt() ?? fallbackId,
      recipeId:
      (json['recipe_id'] as num?)?.toInt() ?? 0,
      text: json['review']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      publishTime: json['date']?.toString() ?? '',
      isCustom: json['is_custom'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'review_id': reviewId,
      'recipe_id': recipeId,
      'review': text,
      'rating': rating,
      'date': publishTime,
      'is_custom': isCustom,
    };
  }

  String get authorName =>
      isCustom ? 'Pengguna RasaNusa' : 'Pengguna Food.com';

  String get authorPhoto => '';

  bool get hasValidRating => rating >= 1 && rating <= 5;
}
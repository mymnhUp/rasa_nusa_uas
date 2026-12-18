
import 'review.dart';

class Place {
  final String id;
  final String name;
  final String address;
  final double rating;
  final int userRatingCount;
  final List<Review> reviews;

  Place({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.userRatingCount,
    required this.reviews,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    final displayName =
        json['displayName'] as Map<String, dynamic>? ?? {};

    final reviewData = json['reviews'] as List? ?? [];

    return Place(
      id: json['id']?.toString() ?? '',
      name: displayName['text']?.toString() ?? 'Tempat Kuliner',
      address: json['formattedAddress']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      userRatingCount: json['userRatingCount'] as int? ?? 0,
      reviews: reviewData
          .whereType<Map<String, dynamic>>()
          .map((item) => Review.fromJson(item))
          .toList(),
    );
  }
}
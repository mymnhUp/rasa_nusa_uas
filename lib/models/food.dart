class Food {
  final int recipeId;
  final String title;
  final String category;
  final int minutes;
  final String summary;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> tags;
  final Map<String, dynamic> nutrition;
  final int reviewCount;
  final int validRatingCount;
  final double averageRating;

  // Penanda asal resep
  final bool isCustom;

  const Food({
    required this.recipeId,
    required this.title,
    required this.category,
    required this.minutes,
    required this.summary,
    required this.ingredients,
    required this.steps,
    required this.tags,
    required this.nutrition,
    required this.reviewCount,
    required this.validRatingCount,
    required this.averageRating,
    this.isCustom = false,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return [];
    }

    return Food(
      recipeId: (json['recipe_id'] as num?)?.toInt() ?? 0,
      title: json['name']?.toString() ?? 'Tanpa Judul',
      category: json['category']?.toString() ?? 'Internasional',
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      summary: json['description']?.toString() ?? '',
      ingredients: stringList(json['ingredients']),
      steps: stringList(json['steps']),
      tags: stringList(json['tags']),
      nutrition: json['nutrition'] is Map
          ? Map<String, dynamic>.from(json['nutrition'])
          : {},
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      validRatingCount:
      (json['valid_rating_count'] as num?)?.toInt() ?? 0,
      averageRating:
      (json['average_rating'] as num?)?.toDouble() ?? 0,
      isCustom: json['is_custom'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipe_id': recipeId,
      'name': title,
      'category': category,
      'minutes': minutes,
      'description': summary,
      'ingredients': ingredients,
      'steps': steps,
      'tags': tags,
      'nutrition': nutrition,
      'review_count': reviewCount,
      'valid_rating_count': validRatingCount,
      'average_rating': averageRating,
      'is_custom': isCustom,
    };
  }

  String get image => '';
  String get author => isCustom ? 'Pengguna RasaNusa' : 'Food.com dataset';
  String get source => isCustom ? 'RasaNusa' : 'Food.com';
  String get url => '';
}
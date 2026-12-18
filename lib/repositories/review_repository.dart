
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/review.dart';
import 'trash_repository.dart';

class ReviewRepository {
  static const String _customKey = 'rasa_nusa_custom_reviews_v1';
  static const String _deletedKey = 'rasa_nusa_deleted_review_ids_v1';

  final TrashRepository _trashRepository = TrashRepository();

  List<Review>? _baseCache;

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  // MEMUAT REVIEW BAWAAN DATASET
  Future<List<Review>> _getBaseReviews() async {
    if (_baseCache != null) return _baseCache!;

    final raw = await rootBundle.loadString(
      'assets/data/reviews.json',
    );

    final decoded = jsonDecode(raw) as List<dynamic>;

    _baseCache = decoded.asMap().entries.map((entry) {
      return Review.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
        fallbackId: entry.key + 1,
      );
    }).toList();

    return _baseCache!;
  }

  // MEMUAT REVIEW BUATAN PENGGUNA
  Future<Map<int, Review>> _getCustomReviews() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_customKey);

    final items = <int, Review>{};

    if (raw == null || raw.isEmpty) return items;

    final decoded = jsonDecode(raw) as List<dynamic>;

    for (final item in decoded) {
      final review = Review.fromJson(
        Map<String, dynamic>.from(item as Map),
      );

      final customReview = Review(
        reviewId: review.reviewId,
        recipeId: review.recipeId,
        text: review.text,
        rating: review.rating,
        publishTime: review.publishTime,
        isCustom: true,
      );

      items[customReview.reviewId] = customReview;
    }

    return items;
  }

  // MENYIMPAN REVIEW BUATAN PENGGUNA
  Future<void> _saveCustomReviews(
      Map<int, Review> items,
      ) async {
    final prefs = await _prefs;

    await prefs.setString(
      _customKey,
      jsonEncode(
        items.values.map((review) => review.toJson()).toList(),
      ),
    );
  }

  // READ: MENGAMBIL SEMUA REVIEW AKTIF
  Future<List<Review>> getReviews() async {
    final prefs = await _prefs;

    final base = await _getBaseReviews();
    final custom = await _getCustomReviews();

    final deletedIds = (prefs.getStringList(_deletedKey) ?? [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();

    final merged = <int, Review>{
      for (final review in base)
        if (!deletedIds.contains(review.reviewId))
          review.reviewId: review,
      ...custom,
    };

    return merged.values.toList();
  }

  // CREATE DAN UPDATE: HANYA REVIEW BUATAN PENGGUNA
  Future<void> saveReview(Review review) async {
    final base = await _getBaseReviews();

    final isDatasetReview = base.any(
          (item) => item.reviewId == review.reviewId,
    );

    if (isDatasetReview || !review.isCustom) {
      throw Exception(
        'Review dataset tidak dapat ditambahkan atau diedit.',
      );
    }

    if (review.rating < 1 || review.rating > 5) {
      throw Exception('Rating harus berada di antara 1 sampai 5.');
    }

    final custom = await _getCustomReviews();

    custom[review.reviewId] = review;

    await _saveCustomReviews(custom);

    final prefs = await _prefs;
    final deleted = prefs.getStringList(_deletedKey) ?? [];

    deleted.remove(review.reviewId.toString());

    await prefs.setStringList(_deletedKey, deleted);
  }

  // DELETE: MEMINDAHKAN REVIEW KE TEMPAT SAMPAH
  Future<void> deleteReview(int reviewId) async {
    final activeReviews = await getReviews();

    Review? review;

    for (final item in activeReviews) {
      if (item.reviewId == reviewId) {
        review = item;
        break;
      }
    }

    if (review == null) {
      throw Exception('Review tidak ditemukan.');
    }

    await _trashRepository.moveToTrash(
      type: 'review',
      id: reviewId,
      data: review.toJson(),
    );

    if (review.isCustom) {
      final custom = await _getCustomReviews();

      custom.remove(reviewId);

      await _saveCustomReviews(custom);
    } else {
      final prefs = await _prefs;
      final deleted = prefs.getStringList(_deletedKey) ?? [];

      if (!deleted.contains(reviewId.toString())) {
        deleted.add(reviewId.toString());
      }

      await prefs.setStringList(_deletedKey, deleted);
    }
  }

  // RESTORE: MEMULIHKAN REVIEW DARI TEMPAT SAMPAH
  Future<void> restoreReview(
      Map<String, dynamic> trashItem,
      ) async {
    if (trashItem['type'] != 'review') {
      throw Exception('Item bukan review.');
    }

    final data = Map<String, dynamic>.from(
      trashItem['data'] as Map,
    );

    final review = Review.fromJson(data);
    final base = await _getBaseReviews();

    final isDatasetReview = base.any(
          (item) => item.reviewId == review.reviewId,
    );

    if (isDatasetReview) {
      final prefs = await _prefs;
      final deleted = prefs.getStringList(_deletedKey) ?? [];

      deleted.remove(review.reviewId.toString());

      await prefs.setStringList(_deletedKey, deleted);
    } else {
      final custom = await _getCustomReviews();

      final restored = Review(
        reviewId: review.reviewId,
        recipeId: review.recipeId,
        text: review.text,
        rating: review.rating,
        publishTime: review.publishTime,
        isCustom: true,
      );

      custom[restored.reviewId] = restored;

      await _saveCustomReviews(custom);
    }

    await _trashRepository.removeTrashItem(
      type: 'review',
      id: review.reviewId,
    );
  }

  // HAPUS REVIEW SECARA PERMANEN DARI TEMPAT SAMPAH
  Future<void> permanentlyDeleteReview(int reviewId) async {
    await _trashRepository.removeTrashItem(
      type: 'review',
      id: reviewId,
    );
  }

  // PENCARIAN REVIEW
  Future<List<Review>> searchReviews(String keyword) async {
    final all = await getReviews();

    final query = keyword.trim().toLowerCase();

    if (query.isEmpty) return all;

    return all.where((review) {
      return review.text.toLowerCase().contains(query) ||
          review.recipeId.toString().contains(query);
    }).toList();
  }

  // REVIEW BERDASARKAN RESEP
  Future<List<Review>> reviewsForRecipe(int recipeId) async {
    final all = await getReviews();

    return all
        .where((review) => review.recipeId == recipeId)
        .toList();
  }
}
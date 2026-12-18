
import 'package:get/get.dart';

import '../models/review.dart';
import '../repositories/review_repository.dart';
import 'activity_controller.dart';

class ReviewController extends GetxController {
  final ReviewRepository repository = ReviewRepository();

  final RxList<Review> reviews = <Review>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  ActivityController get activityController {
    if (Get.isRegistered<ActivityController>()) {
      return Get.find<ActivityController>();
    }

    return Get.put(ActivityController());
  }

  @override
  void onInit() {
    super.onInit();
    loadReviews();
  }

  // Memuat seluruh review
  Future<void> loadReviews() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      reviews.assignAll(await repository.getReviews());
    } catch (e) {
      errorMessage.value = 'Data review gagal dimuat: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // Mencari review
  Future<void> searchReviews(String keyword) async {
    searchQuery.value = keyword;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      reviews.assignAll(
        await repository.searchReviews(keyword),
      );
    } catch (e) {
      errorMessage.value = 'Pencarian review gagal: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // Menambahkan review buatan pengguna
  Future<bool> addReview(Review review) async {
    try {
      await repository.saveReview(review);

      await activityController.addActivity(
        action: 'tambah',
        entityType: 'review',
        entityId: review.reviewId.toString(),
        entityName: 'Review #${review.reviewId}',
        description: 'Menambahkan review: ${review.text}',
      );

      await refreshReviews();
      return true;
    } catch (e) {
      errorMessage.value = 'Review gagal ditambahkan: $e';
      return false;
    }
  }

  // Mengedit review buatan pengguna
  Future<bool> updateReview(Review review) async {
    try {
      if (!review.isCustom) {
        errorMessage.value = 'Review dataset tidak dapat diedit.';
        return false;
      }

      await repository.saveReview(review);

      await activityController.addActivity(
        action: 'edit',
        entityType: 'review',
        entityId: review.reviewId.toString(),
        entityName: 'Review #${review.reviewId}',
        description: 'Memperbarui isi review: ${review.text}',
      );

      await refreshReviews();
      return true;
    } catch (e) {
      errorMessage.value = 'Review gagal diperbarui: $e';
      return false;
    }
  }

  // Menghapus review ke tempat sampah
  Future<bool> deleteReview(int reviewId) async {
    try {
      Review? deletedReview;

      for (final review in reviews) {
        if (review.reviewId == reviewId) {
          deletedReview = review;
          break;
        }
      }

      await repository.deleteReview(reviewId);

      await activityController.addActivity(
        action: 'hapus',
        entityType: 'review',
        entityId: reviewId.toString(),
        entityName: 'Review #$reviewId',
        description: deletedReview != null
            ? 'Menghapus review: ${deletedReview.text}'
            : 'Menghapus review dengan ID $reviewId.',
      );

      await refreshReviews();
      return true;
    } catch (e) {
      errorMessage.value = 'Review gagal dihapus: $e';
      return false;
    }
  }

  // Mengambil review berdasarkan resep
  Future<List<Review>> reviewsForRecipe(int recipeId) {
    return repository.reviewsForRecipe(recipeId);
  }

  // Memperbarui daftar review
  Future<void> refreshReviews() async {
    if (searchQuery.value.trim().isEmpty) {
      await loadReviews();
    } else {
      await searchReviews(searchQuery.value);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/review.dart';
import '../controllers/review_controller.dart';
import '../pages/review_form_page.dart';

class ReviewCard extends StatelessWidget {
  final Review review;
  final String recipeTitle;

  const ReviewCard({
    super.key,
    required this.review,
    this.recipeTitle = 'Resep tidak diketahui',
  });

  Future<void> _deleteReview(BuildContext context) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Review'),
        content: const Text(
          'Review akan dipindahkan ke Tempat Sampah '
              'dan dapat dipulihkan selama 7 hari.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final controller = Get.find<ReviewController>();
    final success = await controller.deleteReview(review.reviewId);

    if (success) {
      Get.snackbar(
        'Berhasil',
        'Review dipindahkan ke Tempat Sampah.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Gagal',
        controller.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _openEditForm() {
    Get.to(
          () => ReviewFormPage(review: review),
    );
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF68452C);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Ulasan untuk: $recipeTitle',
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFEFE4D5),
                  child: Icon(Icons.person, color: brown),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    review.authorName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  review.hasValidRating
                      ? '${review.rating} ★'
                      : 'Tanpa rating',
                  style: const TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Pilihan review',
                  icon: const Icon(
                    Icons.more_vert,
                    color: brown,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openEditForm();
                    } else if (value == 'delete') {
                      _deleteReview(context);
                    }
                  },
                  itemBuilder: (context) => [
                    if (review.isCustom)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: brown),
                            SizedBox(width: 8),
                            Text('Edit Review'),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Hapus Review',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              review.text.isEmpty
                  ? 'Tidak ada teks ulasan.'
                  : review.text,
            ),
            const SizedBox(height: 8),
            Text(
              'Tanggal: ${review.publishTime}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
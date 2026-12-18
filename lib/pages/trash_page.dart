
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/activity_controller.dart';
import '../controllers/recipe_controller.dart';
import '../controllers/review_controller.dart';
import '../repositories/trash_repository.dart';
import '../repositories/recipe_repository.dart';
import '../repositories/review_repository.dart';

class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  final TrashRepository trashRepository = TrashRepository();
  final RecipeRepository recipeRepository = RecipeRepository();
  final ReviewRepository reviewRepository = ReviewRepository();

  List<Map<String, dynamic>> trashItems = [];
  bool isLoading = true;

  static const brown = Color(0xFF68452C);
  static const cream = Color(0xFFFAF7F0);

  // Mengambil ActivityController
  ActivityController get activityController {
    if (Get.isRegistered<ActivityController>()) {
      return Get.find<ActivityController>();
    }

    return Get.put(ActivityController());
  }

  // Mencatat aktivitas ke riwayat
  Future<void> recordActivity({
    required String action,
    required String type,
    required String id,
    required String name,
    required String description,
  }) async {
    await activityController.addActivity(
      action: action,
      entityType: type,
      entityId: id,
      entityName: name,
      description: description,
    );
  }

  @override
  void initState() {
    super.initState();
    loadTrash();
  }

  // Memuat dan memperbarui data tempat sampah
  Future<void> loadTrash() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      await trashRepository.cleanupExpiredItems();

      final result = await trashRepository.getTrashItems();

      if (!mounted) return;

      setState(() {
        trashItems = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      Get.snackbar(
        'Gagal',
        'Data tempat sampah gagal dimuat: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Memulihkan resep atau review
  Future<void> restoreItem(Map<String, dynamic> item) async {
    try {
      final type = item['type']?.toString() ?? '';
      final id = item['id']?.toString() ?? '';

      final data = Map<String, dynamic>.from(
        item['data'] as Map,
      );

      String name;
      String description;

      if (type == 'recipe') {
        name = data['name']?.toString() ??
            data['title']?.toString() ??
            'Resep tanpa judul';

        description = 'Memulihkan resep: $name';

        await recipeRepository.restoreRecipe(item);

        if (Get.isRegistered<RecipeController>()) {
          await Get.find<RecipeController>().refreshRecipes();
        }
      } else if (type == 'review') {
        name = 'Review #$id';

        final reviewText = data['review']?.toString() ??
            data['text']?.toString() ??
            '';

        description = 'Memulihkan review: $reviewText';

        await reviewRepository.restoreReview(item);

        if (Get.isRegistered<ReviewController>()) {
          await Get.find<ReviewController>().refreshReviews();
        }
      } else {
        throw Exception('Jenis data tidak dikenali.');
      }

      // Catat aktivitas pemulihan
      await recordActivity(
        action: 'pulihkan',
        type: type,
        id: id,
        name: name,
        description: description,
      );

      // Perbarui daftar tempat sampah
      await loadTrash();

      if (!mounted) return;

      Get.snackbar(
        'Berhasil',
        type == 'recipe'
            ? 'Resep berhasil dipulihkan dan daftar resep diperbarui.'
            : 'Review berhasil dipulihkan dan daftar review diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Data gagal dipulihkan: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Menghapus data secara permanen
  Future<void> permanentlyDelete(
      Map<String, dynamic> item,
      ) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Permanen'),
        content: const Text(
          'Data ini akan dihapus selamanya dan tidak bisa '
              'dipulihkan. Apakah kamu yakin?',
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
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final type = item['type']?.toString() ?? '';
      final id = (item['id'] as num).toInt();

      final data = Map<String, dynamic>.from(
        item['data'] as Map,
      );

      String name;
      String description;

      if (type == 'recipe') {
        name = data['name']?.toString() ??
            data['title']?.toString() ??
            'Resep tanpa judul';

        description = 'Menghapus permanen resep: $name';

        await recipeRepository.permanentlyDeleteRecipe(id);
      } else if (type == 'review') {
        name = 'Review #$id';

        final reviewText = data['review']?.toString() ??
            data['text']?.toString() ??
            '';

        description = 'Menghapus permanen review: $reviewText';

        await reviewRepository.permanentlyDeleteReview(id);
      } else {
        throw Exception('Jenis data tidak dikenali.');
      }

      // Catat aktivitas penghapusan permanen
      await recordActivity(
        action: 'hapus_permanen',
        type: type,
        id: id.toString(),
        name: name,
        description: description,
      );

      await loadTrash();

      if (!mounted) return;

      Get.snackbar(
        'Berhasil',
        'Data telah dihapus permanen.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Data gagal dihapus permanen: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Menghitung sisa waktu sebelum data dihapus otomatis
  String formatRemainingTime(String deletedAt) {
    final remaining =
    trashRepository.getRemainingTime(deletedAt);

    if (remaining == Duration.zero) {
      return 'Segera dihapus permanen';
    }

    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    final minutes = remaining.inMinutes % 60;

    if (days > 0) {
      return '$days hari $hours jam lagi';
    }

    if (hours > 0) {
      return '$hours jam $minutes menit lagi';
    }

    return '$minutes menit lagi';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text('Tempat Sampah'),
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadTrash,
            icon: const Icon(Icons.refresh),
            tooltip: 'Perbarui',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: brown),
      )
          : trashItems.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delete_outline,
              size: 72,
              color: Color(0xFFBCA58E),
            ),
            SizedBox(height: 12),
            Text(
              'Tempat sampah kosong',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Data yang dihapus akan muncul di sini.',
              style: TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: trashItems.length,
        itemBuilder: (context, index) {
          final item = trashItems[index];

          final data = Map<String, dynamic>.from(
            item['data'] as Map,
          );

          final type =
              item['type']?.toString() ?? '';

          final deletedAt =
              item['deleted_at']?.toString() ?? '';

          final isRecipe = type == 'recipe';

          final title = isRecipe
              ? data['name']?.toString() ??
              data['title']?.toString() ??
              'Resep tanpa judul'
              : 'Review #${item['id']}';

          final description = isRecipe
              ? data['description']?.toString() ?? ''
              : data['review']?.toString() ??
              data['text']?.toString() ??
              '';

          final deletedDate =
          DateTime.tryParse(deletedAt)?.toLocal();

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isRecipe
                            ? Icons.restaurant
                            : Icons.rate_review,
                        color: brown,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: brown,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRecipe ? 'Resep' : 'Review',
                    style: const TextStyle(
                      color: brown,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    deletedDate == null
                        ? 'Tanggal penghapusan tidak tersedia'
                        : 'Dihapus: $deletedDate',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRemainingTime(deletedAt),
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Divider(height: 22),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: () => restoreItem(item),
                        icon: const Icon(
                          Icons.restore,
                          size: 18,
                        ),
                        label: const Text('Pulihkan'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            permanentlyDelete(item),
                        icon: const Icon(
                          Icons.delete_forever,
                          size: 18,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Hapus Permanen',
                          style: TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/activity_controller.dart';
import '../models/activity_log.dart';
import '../widgets/loading_widget.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  Color getActionColor(String action) {
    switch (action) {
      case 'tambah':
        return Colors.green;
      case 'edit':
        return Colors.orange;
      case 'hapus':
        return Colors.red;
      case 'pulihkan':
        return Colors.blue;
      case 'hapus_permanen':
        return Colors.red.shade900;
      default:
        return Colors.grey;
    }
  }

  IconData getActionIcon(String action) {
    switch (action) {
      case 'tambah':
        return Icons.add_circle_outline;
      case 'edit':
        return Icons.edit_outlined;
      case 'hapus':
        return Icons.delete_outline;
      case 'pulihkan':
        return Icons.restore;
      case 'hapus_permanen':
        return Icons.delete_forever;
      default:
        return Icons.history;
    }
  }

  String formatAction(String action) {
    switch (action) {
      case 'tambah':
        return 'Menambahkan';
      case 'edit':
        return 'Mengedit';
      case 'hapus':
        return 'Menghapus';
      case 'pulihkan':
        return 'Memulihkan';
      case 'hapus_permanen':
        return 'Menghapus Permanen';
      default:
        return action;
    }
  }

  String formatDate(DateTime date) {
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year • $hour:$minute';
  }

  Future<void> confirmClearHistory(
      ActivityController controller,
      ) async {
    if (controller.activities.isEmpty) return;

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Riwayat?'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus seluruh riwayat aktivitas?',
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

    if (confirmed == true) {
      await controller.clearActivities();

      Get.snackbar(
        'Berhasil',
        'Riwayat aktivitas berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Widget buildActivityCard(ActivityLog activity) {
    final color = getActionColor(activity.action);

    final entityType = activity.entityType == 'recipe'
        ? 'Resep'
        : 'Review';

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              child: Icon(
                getActionIcon(activity.action),
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${formatAction(activity.action)} $entityType',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF68452C),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    activity.entityName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity.description,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatDate(activity.createdAt),
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ActivityController>()
        ? Get.find<ActivityController>()
        : Get.put(ActivityController());

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        backgroundColor: const Color(0xFFFAF7F0),
        foregroundColor: const Color(0xFF68452C),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshActivities,
          ),
          IconButton(
            tooltip: 'Hapus semua riwayat',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => confirmClearHistory(controller),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget();
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Text(controller.errorMessage.value),
          );
        }

        if (controller.activities.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refreshActivities,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 140),
                Icon(
                  Icons.history,
                  size: 65,
                  color: Colors.brown.shade200,
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'Belum Ada Riwayat Aktivitas',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF68452C),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Aktivitas kamu akan muncul di sini.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshActivities,
          color: const Color(0xFF68452C),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: controller.activities.length,
            itemBuilder: (context, index) {
              return buildActivityCard(
                controller.activities[index],
              );
            },
          ),
        );
      }),
    );
  }
}

import 'package:get/get.dart';

import '../models/activity_log.dart';
import '../repositories/activity_repository.dart';

class ActivityController extends GetxController {
  final ActivityRepository repository = ActivityRepository();

  final RxList<ActivityLog> activities = <ActivityLog>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadActivities();
  }

  Future<void> loadActivities() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await repository.getActivities();

      activities.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat riwayat aktivitas.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addActivity({
    required String action,
    required String entityType,
    required String entityId,
    required String entityName,
    required String description,
  }) async {
    try {
      final activity = ActivityLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        action: action,
        entityType: entityType,
        entityId: entityId,
        entityName: entityName,
        description: description,
        createdAt: DateTime.now(),
      );

      await repository.addActivity(activity);
      await loadActivities();
    } catch (e) {
      errorMessage.value = 'Gagal menyimpan riwayat aktivitas.';
    }
  }

  Future<void> clearActivities() async {
    try {
      await repository.clearActivities();
      activities.clear();
      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'Gagal menghapus riwayat aktivitas.';
    }
  }

  Future<void> refreshActivities() async {
    await loadActivities();
  }
}

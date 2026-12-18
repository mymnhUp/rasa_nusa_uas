
import 'package:get/get.dart';

import '../models/food.dart';
import '../repositories/recipe_repository.dart';
import 'activity_controller.dart';

class RecipeController extends GetxController {
  final RecipeRepository repository = RecipeRepository();

  final RxList<Food> recipes = <Food>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  // Mengakses ActivityController
  ActivityController get activityController {
    if (Get.isRegistered<ActivityController>()) {
      return Get.find<ActivityController>();
    }

    return Get.put(ActivityController());
  }

  @override
  void onInit() {
    super.onInit();
    loadRecipes();
  }

  // ==========================================
  // READ: MEMUAT SELURUH RESEP
  // ==========================================

  Future<void> loadRecipes() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      recipes.assignAll(
        await repository.getRecipes(),
      );
    } catch (e) {
      errorMessage.value = 'Data resep gagal dimuat: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ==========================================
  // SEARCH: MENCARI RESEP
  // ==========================================

  Future<void> searchRecipes(String keyword) async {
    searchQuery.value = keyword;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      recipes.assignAll(
        await repository.searchRecipes(keyword),
      );
    } catch (e) {
      errorMessage.value = 'Pencarian resep gagal: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ==========================================
  // CREATE: MENAMBAHKAN RESEP
  // ==========================================

  Future<bool> addRecipe(Food food) async {
    try {
      await repository.saveRecipe(food);

      await refreshRecipes();

      await activityController.addActivity(
        action: 'tambah',
        entityType: 'recipe',
        entityId: food.recipeId.toString(),
        entityName: food.title,
        description: 'Menambahkan resep ${food.title}.',
      );

      return true;
    } catch (e) {
      errorMessage.value = 'Resep gagal ditambahkan: $e';
      return false;
    }
  }

  // ==========================================
  // UPDATE: MENGUBAH RESEP
  // ==========================================

  Future<bool> updateRecipe(Food food) async {
    try {
      await repository.saveRecipe(food);

      await refreshRecipes();

      await activityController.addActivity(
        action: 'edit',
        entityType: 'recipe',
        entityId: food.recipeId.toString(),
        entityName: food.title,
        description: 'Mengubah resep ${food.title}.',
      );

      return true;
    } catch (e) {
      errorMessage.value = 'Resep gagal diperbarui: $e';
      return false;
    }
  }

  // ==========================================
  // DELETE: MENGHAPUS RESEP
  // ==========================================

  Future<bool> deleteRecipe(int recipeId) async {
    try {
      final food = recipes.firstWhereOrNull(
            (item) => item.recipeId == recipeId,
      );

      await repository.deleteRecipe(recipeId);

      await refreshRecipes();

      await activityController.addActivity(
        action: 'hapus',
        entityType: 'recipe',
        entityId: recipeId.toString(),
        entityName: food?.title ?? 'Resep #$recipeId',
        description:
        'Menghapus resep ${food?.title ?? '#$recipeId'}.',
      );

      return true;
    } catch (e) {
      errorMessage.value = 'Resep gagal dihapus: $e';
      return false;
    }
  }

  // ==========================================
  // REFRESH: MEMPERBARUI DAFTAR RESEP
  // ==========================================

  Future<void> refreshRecipes() async {
    if (searchQuery.value.isEmpty) {
      await loadRecipes();
    } else {
      await searchRecipes(searchQuery.value);
    }
  }
}
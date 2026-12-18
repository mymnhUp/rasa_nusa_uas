
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recipe_controller.dart';
import '../widgets/food_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'food_detail_page.dart';
import 'recipe_form_page.dart';

class FoodListPage extends StatefulWidget {
  const FoodListPage({super.key});

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> confirmDelete(
      RecipeController controller,
      int recipeId,
      String recipeTitle,
      ) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Resep'),
        content: Text(
          'Apakah kamu yakin ingin menghapus "$recipeTitle"? '
              'Resep akan dipindahkan ke Tempat Sampah selama 7 hari.',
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

    final success = await controller.deleteRecipe(recipeId);

    if (success) {
      Get.snackbar(
        'Berhasil',
        'Resep dipindahkan ke Tempat Sampah.',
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

  Future<void> refreshData(RecipeController controller) async {
    await controller.refreshRecipes();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RecipeController>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppBar(
        title: const Text('Jelajahi Resep'),
        backgroundColor: const Color(0xFFFAF7F0),
        foregroundColor: const Color(0xFF68452C),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh resep',
            icon: const Icon(Icons.refresh),
            onPressed: () => refreshData(controller),
          ),
          IconButton(
            tooltip: 'Tambah resep',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              Get.to(() => const RecipeFormPage());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: searchController,
              onSubmitted: controller.searchRecipes,
              decoration: InputDecoration(
                hintText: 'Cari nama resep, bahan, atau kata kunci...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();
                    controller.searchRecipes('');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingWidget();
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return AppErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.refreshRecipes,
                );
              }

              if (controller.recipes.isEmpty) {
                return RefreshIndicator(
                  color: const Color(0xFF68452C),
                  onRefresh: () => refreshData(controller),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 180),
                      Center(
                        child: Text('Resep tidak ditemukan.'),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: const Color(0xFF68452C),
                onRefresh: () => refreshData(controller),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: controller.recipes.length,
                  itemBuilder: (context, index) {
                    final food = controller.recipes[index];

                    return FoodCard(
                      food: food,
                      onTap: () {
                        Get.to(
                              () => FoodDetailPage(food: food),
                        );
                      },
                      onEdit: food.isCustom
                          ? () {
                        Get.to(
                              () => RecipeFormPage(food: food),
                        );
                      }
                          : null,
                      onDelete: () {
                        confirmDelete(
                          controller,
                          food.recipeId,
                          food.title,
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
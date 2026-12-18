
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/review_controller.dart';
import '../models/food.dart';
import '../repositories/recipe_repository.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/review_card.dart';
import 'review_form_page.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final searchController = TextEditingController();
  final recipeRepository = RecipeRepository();

  late Future<List<Food>> recipesFuture;

  @override
  void initState() {
    super.initState();
    recipesFuture = recipeRepository.getRecipes();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshData(ReviewController controller) async {
    setState(() {
      recipesFuture = recipeRepository.getRecipes();
    });

    await controller.refreshReviews();
    await recipesFuture;
  }

  Future<void> openReviewForm(ReviewController controller) async {
    await Get.to(() => const ReviewFormPage());

    if (!mounted) return;

    await refreshData(controller);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReviewController>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppBar(
        title: const Text('Review Resep'),
        backgroundColor: const Color(0xFFFAF7F0),
        foregroundColor: const Color(0xFF68452C),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh review',
            icon: const Icon(Icons.refresh),
            onPressed: () => refreshData(controller),
          ),
          IconButton(
            tooltip: 'Tambah review',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => openReviewForm(controller),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama resep atau isi ulasan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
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
            child: FutureBuilder<List<Food>>(
              future: recipesFuture,
              builder: (context, recipeSnapshot) {
                if (recipeSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const LoadingWidget();
                }

                if (recipeSnapshot.hasError ||
                    !recipeSnapshot.hasData) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Data nama resep gagal dimuat.'),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              recipesFuture =
                                  recipeRepository.getRecipes();
                            });
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final recipeNames = <int, String>{
                  for (final food in recipeSnapshot.data!)
                    food.recipeId: food.title,
                };

                return Obx(() {
                  if (controller.isLoading.value) {
                    return const LoadingWidget();
                  }

                  if (controller.errorMessage.value.isNotEmpty) {
                    return AppErrorWidget(
                      message: controller.errorMessage.value,
                      onRetry: controller.refreshReviews,
                    );
                  }

                  final query =
                  searchController.text.trim().toLowerCase();

                  final filteredReviews =
                  controller.reviews.where((review) {
                    final recipeName =
                    (recipeNames[review.recipeId] ?? '')
                        .toLowerCase();

                    return query.isEmpty ||
                        recipeName.contains(query) ||
                        review.text.toLowerCase().contains(query) ||
                        review.recipeId.toString().contains(query);
                  }).toList();

                  return RefreshIndicator(
                    color: const Color(0xFF68452C),
                    onRefresh: () => refreshData(controller),
                    child: filteredReviews.isEmpty
                        ? ListView(
                      physics:
                      const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 180),
                        Center(
                          child: Text('Review tidak ditemukan.'),
                        ),
                      ],
                    )
                        : ListView.builder(
                      physics:
                      const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      itemCount: filteredReviews.length,
                      itemBuilder: (_, index) {
                        final review = filteredReviews[index];

                        return ReviewCard(
                          review: review,
                          recipeTitle:
                          recipeNames[review.recipeId] ??
                              'Resep tidak ditemukan',
                        );
                      },
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/review_controller.dart';
import '../models/food.dart';
import '../models/review.dart';
import '../repositories/recipe_repository.dart';

class ReviewFormPage extends StatefulWidget {
  final Review? review;

  const ReviewFormPage({
    super.key,
    this.review,
  });

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  static const Color brown = Color(0xFF68452C);
  static const Color cream = Color(0xFFFAF7F0);

  final RecipeRepository recipeRepository = RecipeRepository();

  final ReviewController reviewController =
  Get.find<ReviewController>();

  final TextEditingController textController =
  TextEditingController();

  final TextEditingController recipeSearchController =
  TextEditingController();

  late Future<List<Food>> recipesFuture;

  int? selectedRecipeId;
  int selectedRating = 5;
  bool isSaving = false;

  String searchQuery = '';

  bool get isEditing => widget.review != null;

  @override
  void initState() {
    super.initState();

    recipesFuture = recipeRepository.getRecipes();

    if (isEditing) {
      final review = widget.review!;

      selectedRecipeId = review.recipeId;
      selectedRating = review.rating;
      textController.text = review.text;
    }
  }

  @override
  void dispose() {
    textController.dispose();
    recipeSearchController.dispose();
    super.dispose();
  }

  // Menyimpan review
  Future<void> saveReview() async {
    if (selectedRecipeId == null) {
      Get.snackbar(
        'Perhatian',
        'Silakan pilih resep terlebih dahulu.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (textController.text.trim().isEmpty) {
      Get.snackbar(
        'Perhatian',
        'Silakan tulis ulasan terlebih dahulu.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final now = DateTime.now();

    final review = Review(
      reviewId: widget.review?.reviewId ??
          now.microsecondsSinceEpoch,
      recipeId: selectedRecipeId!,
      text: textController.text.trim(),
      rating: selectedRating,
      publishTime: widget.review?.publishTime ??
          now.toIso8601String().split('T').first,
      isCustom: true,
    );

    bool success;

    if (isEditing) {
      success = await reviewController.updateReview(review);
    } else {
      success = await reviewController.addReview(review);
    }

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    if (success) {
      Get.back(result: true);

      Get.snackbar(
        'Berhasil',
        isEditing
            ? 'Review berhasil diperbarui.'
            : 'Review berhasil ditambahkan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Gagal',
        reviewController.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Widget pencarian resep
  Widget buildRecipeSearch(List<Food> recipes) {
    final filteredRecipes = recipes.where((food) {
      return food.title.toLowerCase().contains(
        searchQuery.toLowerCase().trim(),
      );
    }).toList();

    final selectedRecipe = recipes.firstWhereOrNull(
          (food) => food.recipeId == selectedRecipeId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih Resep',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 8),

        // Kolom pencarian
        TextField(
          controller: recipeSearchController,
          onChanged: (value) {
            setState(() {
              searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Ketik nama resep yang ingin diulas...',
            hintStyle: const TextStyle(fontSize: 13),
            prefixIcon: const Icon(
              Icons.search,
              color: brown,
            ),
            suffixIcon: recipeSearchController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                recipeSearchController.clear();

                setState(() {
                  searchQuery = '';
                });
              },
            )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Hasil pencarian
        if (searchQuery.trim().isNotEmpty)
          Container(
            constraints: const BoxConstraints(
              maxHeight: 220,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: brown.withOpacity(0.15),
              ),
            ),
            child: filteredRecipes.isEmpty
                ? const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Resep tidak ditemukan.',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            )
                : ListView.separated(
              shrinkWrap: true,
              itemCount: filteredRecipes.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: brown.withOpacity(0.1),
              ),
              itemBuilder: (context, index) {
                final food = filteredRecipes[index];

                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.restaurant_menu,
                    color: brown,
                  ),
                  title: Text(
                    food.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: brown,
                  ),
                  onTap: () {
                    setState(() {
                      selectedRecipeId = food.recipeId;
                      searchQuery = '';
                      recipeSearchController.clear();
                    });
                  },
                );
              },
            ),
          ),

        // Resep yang sudah dipilih
        if (selectedRecipe != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: brown.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: brown.withOpacity(0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: brown,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resep terpilih',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        selectedRecipe.title,
                        style: const TextStyle(
                          color: brown,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Ganti resep',
                  onPressed: () {
                    setState(() {
                      selectedRecipeId = null;
                    });
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: brown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Review' : 'Tambah Review',
        ),
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
      ),
      body: FutureBuilder<List<Food>>(
        future: recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: brown),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text('Daftar resep gagal dimuat.'),
            );
          }

          final recipes = snapshot.data!;

          final recipeExists = recipes.any(
                (food) => food.recipeId == selectedRecipeId,
          );

          if (isEditing &&
              selectedRecipeId != null &&
              !recipeExists) {
            return const Center(
              child: Text(
                'Resep yang terkait dengan review tidak ditemukan.',
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pencarian dan pemilihan resep
                buildRecipeSearch(recipes),

                const SizedBox(height: 24),

                // Rating
                const Text(
                  'Berikan Rating',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final rating = index + 1;

                    return IconButton(
                      onPressed: () {
                        setState(() {
                          selectedRating = rating;
                        });
                      },
                      icon: Icon(
                        rating <= selectedRating
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 36,
                      ),
                    );
                  }),
                ),

                Center(
                  child: Text(
                    '$selectedRating dari 5 bintang',
                    style: const TextStyle(
                      color: brown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Isi review
                const Text(
                  'Tulis Review',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: textController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText:
                    'Ceritakan pengalamanmu mencoba resep ini...',
                    filled: true,
                    fillColor: Colors.white,
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Tombol simpan
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : saveReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brown,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSaving
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : Text(
                      isEditing
                          ? 'Simpan Perubahan'
                          : 'Simpan Review',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
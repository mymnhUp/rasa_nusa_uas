
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recipe_controller.dart';
import '../models/food.dart';

class RecipeFormPage extends StatefulWidget {
  final Food? food;

  const RecipeFormPage({super.key, this.food});

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final minutesController = TextEditingController();
  final summaryController = TextEditingController();
  final ingredientsController = TextEditingController();
  final stepsController = TextEditingController();

  final RecipeController recipeController =
  Get.find<RecipeController>();

  bool isSaving = false;

  bool get isEditing => widget.food != null;

  @override
  void initState() {
    super.initState();

    final food = widget.food;

    if (food != null) {
      titleController.text = food.title;
      categoryController.text = food.category;
      minutesController.text = food.minutes.toString();
      summaryController.text = food.summary;
      ingredientsController.text = food.ingredients.join('\n');
      stepsController.text = food.steps.join('\n');
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    minutesController.dispose();
    summaryController.dispose();
    ingredientsController.dispose();
    stepsController.dispose();
    super.dispose();
  }

  List<String> parseLines(String value) {
    return value
        .split('\n')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  Future<void> saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    final oldFood = widget.food;

    final food = Food(
      recipeId: oldFood?.recipeId ??
          DateTime.now().microsecondsSinceEpoch,
      isCustom: true,
      title: titleController.text.trim(),
      category: categoryController.text.trim(),
      minutes: int.parse(minutesController.text.trim()),
      summary: summaryController.text.trim(),
      ingredients: parseLines(ingredientsController.text),
      steps: parseLines(stepsController.text),
      tags: oldFood?.tags ?? [],
      nutrition: oldFood?.nutrition ?? {},
      reviewCount: oldFood?.reviewCount ?? 0,
      validRatingCount: oldFood?.validRatingCount ?? 0,
      averageRating: oldFood?.averageRating ?? 0,
    );

    final success = isEditing
        ? await recipeController.updateRecipe(food)
        : await recipeController.addRecipe(food);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    if (success) {
      Get.back();

      Get.snackbar(
        'Berhasil',
        isEditing
            ? 'Resep berhasil diperbarui.'
            : 'Resep berhasil ditambahkan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Gagal',
        recipeController.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ??
                (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label wajib diisi';
              }
              return null;
            },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF68452C);
    const cream = Color(0xFFFAF7F0);

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Resep' : 'Tambah Resep'),
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            buildField(
              label: 'Nama Resep',
              controller: titleController,
              hint: 'Contoh: Chicken Alfredo',
            ),
            buildField(
              label: 'Kategori',
              controller: categoryController,
              hint: 'Contoh: Italian',
            ),
            buildField(
              label: 'Durasi Memasak (menit)',
              controller: minutesController,
              keyboardType: TextInputType.number,
              validator: (value) {
                final number = int.tryParse(value ?? '');

                if (number == null || number <= 0) {
                  return 'Masukkan durasi dalam angka yang valid';
                }

                return null;
              },
            ),
            buildField(
              label: 'Deskripsi',
              controller: summaryController,
              maxLines: 3,
            ),
            buildField(
              label: 'Bahan-bahan',
              controller: ingredientsController,
              hint: 'Satu bahan untuk setiap baris',
              maxLines: 5,
            ),
            buildField(
              label: 'Langkah Memasak',
              controller: stepsController,
              hint: 'Satu langkah untuk setiap baris',
              maxLines: 6,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveRecipe,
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
                      : 'Tambah Resep',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

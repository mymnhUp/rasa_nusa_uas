import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/food.dart';
import 'trash_repository.dart';

class RecipeRepository {
  static const String _customKey = 'rasa_nusa_custom_recipes_v1';
  static const String _deletedKey = 'rasa_nusa_deleted_recipe_ids_v1';

  final TrashRepository _trashRepository = TrashRepository();

  List<Food>? _baseCache;

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  Future<List<Food>> _getBaseRecipes() async {
    if (_baseCache != null) return _baseCache!;

    final raw = await rootBundle.loadString(
      'assets/data/recipes.json',
    );

    final decoded = jsonDecode(raw) as List<dynamic>;

    _baseCache = decoded.map((item) {
      return Food.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();

    return _baseCache!;
  }

  Future<Map<int, Food>> _getCustomRecipes() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_customKey);
    final items = <int, Food>{};

    if (raw == null || raw.isEmpty) return items;

    final decoded = jsonDecode(raw) as List<dynamic>;

    for (final item in decoded) {
      final food = Food.fromJson(
        Map<String, dynamic>.from(item as Map),
      );

      items[food.recipeId] = Food(
        recipeId: food.recipeId,
        title: food.title,
        category: food.category,
        minutes: food.minutes,
        summary: food.summary,
        ingredients: food.ingredients,
        steps: food.steps,
        tags: food.tags,
        nutrition: food.nutrition,
        reviewCount: food.reviewCount,
        validRatingCount: food.validRatingCount,
        averageRating: food.averageRating,
        isCustom: true,
      );
    }

    return items;
  }

  Future<void> _saveCustomRecipes(
      Map<int, Food> items,
      ) async {
    final prefs = await _prefs;

    await prefs.setString(
      _customKey,
      jsonEncode(
        items.values.map((food) => food.toJson()).toList(),
      ),
    );
  }

  Future<List<Food>> getRecipes() async {
    final prefs = await _prefs;
    final base = await _getBaseRecipes();
    final custom = await _getCustomRecipes();

    final deletedIds = (prefs.getStringList(_deletedKey) ?? [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();

    final merged = <int, Food>{
      for (final food in base)
        if (!deletedIds.contains(food.recipeId))
          food.recipeId: food,
      ...custom,
    };

    final result = merged.values.toList();

    result.sort(
          (a, b) => a.title.toLowerCase().compareTo(
        b.title.toLowerCase(),
      ),
    );

    return result;
  }

  // CREATE dan UPDATE hanya untuk resep buatan pengguna.
  Future<void> saveRecipe(Food recipe) async {
    final base = await _getBaseRecipes();

    final isDatasetRecipe = base.any(
          (food) => food.recipeId == recipe.recipeId,
    );

    if (isDatasetRecipe || !recipe.isCustom) {
      throw Exception(
        'Resep dataset tidak dapat ditambahkan atau diedit.',
      );
    }

    final items = await _getCustomRecipes();
    items[recipe.recipeId] = recipe;

    await _saveCustomRecipes(items);

    final prefs = await _prefs;
    final deleted = prefs.getStringList(_deletedKey) ?? [];

    deleted.remove(recipe.recipeId.toString());

    await prefs.setStringList(_deletedKey, deleted);
  }

  // DELETE: Dataset dan resep buatan pengguna masuk tempat sampah.
  Future<void> deleteRecipe(int recipeId) async {
    final activeRecipes = await getRecipes();

    Food? recipe;

    for (final food in activeRecipes) {
      if (food.recipeId == recipeId) {
        recipe = food;
        break;
      }
    }

    if (recipe == null) {
      throw Exception('Resep tidak ditemukan.');
    }

    await _trashRepository.moveToTrash(
      type: 'recipe',
      id: recipeId,
      data: recipe.toJson(),
    );

    if (recipe.isCustom) {
      final custom = await _getCustomRecipes();
      custom.remove(recipeId);
      await _saveCustomRecipes(custom);
    } else {
      final prefs = await _prefs;
      final deleted = prefs.getStringList(_deletedKey) ?? [];

      if (!deleted.contains(recipeId.toString())) {
        deleted.add(recipeId.toString());
      }

      await prefs.setStringList(_deletedKey, deleted);
    }
  }

  // RESTORE: Mengembalikan resep dari tempat sampah.
  Future<void> restoreRecipe(
      Map<String, dynamic> trashItem,
      ) async {
    if (trashItem['type'] != 'recipe') {
      throw Exception('Item bukan resep.');
    }

    final data = Map<String, dynamic>.from(
      trashItem['data'] as Map,
    );

    final recipe = Food.fromJson(data);
    final base = await _getBaseRecipes();

    final isDatasetRecipe = base.any(
          (food) => food.recipeId == recipe.recipeId,
    );

    if (isDatasetRecipe) {
      final prefs = await _prefs;
      final deleted = prefs.getStringList(_deletedKey) ?? [];

      deleted.remove(recipe.recipeId.toString());

      await prefs.setStringList(_deletedKey, deleted);
    } else {
      final custom = await _getCustomRecipes();

      final restored = Food(
        recipeId: recipe.recipeId,
        title: recipe.title,
        category: recipe.category,
        minutes: recipe.minutes,
        summary: recipe.summary,
        ingredients: recipe.ingredients,
        steps: recipe.steps,
        tags: recipe.tags,
        nutrition: recipe.nutrition,
        reviewCount: recipe.reviewCount,
        validRatingCount: recipe.validRatingCount,
        averageRating: recipe.averageRating,
        isCustom: true,
      );

      custom[restored.recipeId] = restored;
      await _saveCustomRecipes(custom);
    }

    await _trashRepository.removeTrashItem(
      type: 'recipe',
      id: recipe.recipeId,
    );
  }

  Future<void> permanentlyDeleteRecipe(int recipeId) async {
    await _trashRepository.removeTrashItem(
      type: 'recipe',
      id: recipeId,
    );
  }

  Future<List<Food>> searchRecipes(String keyword) async {
    final all = await getRecipes();
    final query = keyword.trim().toLowerCase();

    if (query.isEmpty) return all;

    return all.where((food) {
      final searchable = [
        food.title,
        food.summary,
        food.category,
        ...food.ingredients,
        ...food.tags,
      ].join(' ').toLowerCase();

      return searchable.contains(query);
    }).toList();
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/food.dart';

class RecipeApiService {
  final String baseUrl = ApiConfig.dapurUmamiBaseUrl;

  Future<List<Food>> searchRecipes(
      String keyword, {
        int page = 1,
      }) async {
    if (ApiConfig.dapurUmamiApiKey.isEmpty) {
      throw Exception('API Key RuangAPI belum dikonfigurasi.');
    }

    final uri = Uri.parse('$baseUrl/search').replace(
      queryParameters: {
        'query': keyword,
        'page': page.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'x-api-key': ApiConfig.dapurUmamiApiKey,
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil resep. Status: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> data =
    jsonDecode(response.body);

    if (data['status'] != 'success') {
      throw Exception(
        data['message'] ?? 'API mengembalikan kesalahan.',
      );
    }

    final content = data['content'];

    if (content is! Map<String, dynamic>) {
      throw Exception('Format respons API tidak sesuai.');
    }

    final items = content['items'];

    if (items is! List) {
      throw Exception('Data resep tidak ditemukan.');
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map((item) => Food.fromJson(item))
        .toList();
  }
}
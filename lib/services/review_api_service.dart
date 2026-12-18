
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/place.dart';

class ReviewApiService {
  static const String baseUrl =
      'https://places.googleapis.com/v1';

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'X-Goog-Api-Key': ApiConfig.googlePlacesApiKey,
    'X-Goog-FieldMask':
    'places.id,places.displayName,places.formattedAddress,'
        'places.rating,places.userRatingCount',
  };

  void _checkApiKey() {
    if (ApiConfig.googlePlacesApiKey.isEmpty) {
      throw Exception('Google Places API Key belum dikonfigurasi.');
    }
  }

  Future<List<Place>> searchPlaces(String keyword) async {
    _checkApiKey();

    final uri = Uri.parse('$baseUrl/places:searchText');

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({
        'textQuery': keyword,
        'languageCode': 'id',
        'regionCode': 'ID',
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mencari tempat: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final places = data['places'] as List? ?? [];

    return places
        .whereType<Map<String, dynamic>>()
        .map((item) => Place.fromJson(item))
        .toList();
  }

  Future<Place> getPlaceDetails(String placeId) async {
    _checkApiKey();

    final uri = Uri.parse('$baseUrl/places/$placeId');

    final detailHeaders = {
      'X-Goog-Api-Key': ApiConfig.googlePlacesApiKey,
      'X-Goog-FieldMask':
      'id,displayName,formattedAddress,rating,'
          'userRatingCount,reviews',
    };

    final response = await http.get(
      uri,
      headers: detailHeaders,
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil detail tempat: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return Place.fromJson(data);
  }
}
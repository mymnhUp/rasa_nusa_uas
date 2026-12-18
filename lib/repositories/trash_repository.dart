import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TrashRepository {
  static const String _trashKey = 'rasa_nusa_trash_v1';

  static const Duration retentionPeriod = Duration(days: 7);

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  // Menambahkan data ke tempat sampah
  Future<void> moveToTrash({
    required String type,
    required int id,
    required Map<String, dynamic> data,
  }) async {
    await cleanupExpiredItems();

    final prefs = await _prefs;
    final items = await getTrashItems();

    // Hindari menyimpan data yang sama dua kali.
    items.removeWhere(
          (item) => item['type'] == type && item['id'] == id,
    );

    items.add({
      'type': type,
      'id': id,
      'deleted_at': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    });

    await prefs.setString(_trashKey, jsonEncode(items));
  }

  // Mengambil seluruh data tempat sampah
  Future<List<Map<String, dynamic>>> getTrashItems() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_trashKey);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List;

      return decoded
          .map(
            (item) => Map<String, dynamic>.from(item as Map),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Menghapus otomatis data yang sudah lebih dari 7 hari
  Future<void> cleanupExpiredItems() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_trashKey);

    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as List;
      final now = DateTime.now().toUtc();

      final remaining = decoded.where((item) {
        final data = Map<String, dynamic>.from(item as Map);
        final deletedAt = DateTime.tryParse(
          data['deleted_at']?.toString() ?? '',
        );

        if (deletedAt == null) return false;

        return now.difference(deletedAt) < retentionPeriod;
      }).toList();

      await prefs.setString(_trashKey, jsonEncode(remaining));
    } catch (_) {
      await prefs.setString(_trashKey, jsonEncode([]));
    }
  }

  // Menghapus satu item setelah dipulihkan atau dihapus permanen
  Future<void> removeTrashItem({
    required String type,
    required int id,
  }) async {
    final prefs = await _prefs;
    final items = await getTrashItems();

    items.removeWhere(
          (item) => item['type'] == type && item['id'] == id,
    );

    await prefs.setString(_trashKey, jsonEncode(items));
  }

  // Menghitung sisa waktu penyimpanan
  Duration getRemainingTime(String deletedAt) {
    final date = DateTime.tryParse(deletedAt);

    if (date == null) return Duration.zero;

    final expiry = date.add(retentionPeriod);
    final remaining = expiry.difference(DateTime.now().toUtc());

    return remaining.isNegative ? Duration.zero : remaining;
  }
}


import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity_log.dart';

class ActivityRepository {
  static const String _storageKey = 'rasa_nusa_activity_logs_v1';

  Future<List<ActivityLog>> getActivities() async {
    final prefs = await SharedPreferences.getInstance();

    final storedData = prefs.getString(_storageKey);

    if (storedData == null || storedData.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decodedData = jsonDecode(storedData);

      final activities = decodedData
          .map(
            (item) => ActivityLog.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();

      activities.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return activities;
    } catch (e) {
      return [];
    }
  }

  Future<void> addActivity(ActivityLog activity) async {
    final activities = await getActivities();

    activities.insert(0, activity);

    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      activities.map((item) => item.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encodedData);
  }

  Future<void> clearActivities() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LessonHistoryService {
  LessonHistoryService._();
  static final LessonHistoryService instance = LessonHistoryService._();

  static const String _key = 'lesson_history';
  static const int _maxItems = 50;

  Future<List<Map<String, dynamic>>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final list = json.decode(raw) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading lesson history: $e');
      return [];
    }
  }

  Future<void> recordView(String lessonId, String lessonTitle, String courseId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      List<Map<String, dynamic>> history = [];
      if (raw != null && raw.isNotEmpty) {
        history = (json.decode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
      }
      history.removeWhere((item) => item['lesson_id'] == lessonId);
      history.insert(0, {
        'lesson_id': lessonId,
        'lesson_title': lessonTitle,
        'course_id': courseId,
        'viewed_at': DateTime.now().toIso8601String(),
      });
      if (history.length > _maxItems) {
        history = history.sublist(0, _maxItems);
      }
      await prefs.setString(_key, json.encode(history));
    } catch (e) {
      if (kDebugMode) debugPrint('Error recording lesson history: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      if (kDebugMode) debugPrint('Error clearing lesson history: $e');
    }
  }
}

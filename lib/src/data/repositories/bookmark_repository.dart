import 'package:flutter/foundation.dart';
import '../datasources/local/database_helper.dart';
import 'package:uuid/uuid.dart';

class BookmarkRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<bool> isBookmarked(String lessonId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return false;
      final result = await db.query('bookmarks', where: 'lesson_id = ?', whereArgs: [lessonId]);
      return result.isNotEmpty;
    } catch (e) {
      if (kDebugMode) debugPrint('Error checking bookmark: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAllBookmarks() async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return [];
      return await db.query('bookmarks', orderBy: 'created_at DESC');
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading bookmarks: $e');
      return [];
    }
  }

  Future<void> toggleBookmark(String lessonId, String lessonTitle, String courseId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return;
      final existing = await db.query('bookmarks', where: 'lesson_id = ?', whereArgs: [lessonId]);
      if (existing.isNotEmpty) {
        await db.delete('bookmarks', where: 'lesson_id = ?', whereArgs: [lessonId]);
      } else {
        await db.insert('bookmarks', {
          'id': _uuid.v4(),
          'lesson_id': lessonId,
          'lesson_title': lessonTitle,
          'course_id': courseId,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error toggling bookmark: $e');
    }
  }
}

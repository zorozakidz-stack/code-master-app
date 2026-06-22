import 'package:flutter/foundation.dart';
import '../datasources/local/database_helper.dart';
import 'package:uuid/uuid.dart';

class DownloadRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<bool> isDownloaded(String lessonId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return false;
      final result = await db.query('downloads', where: 'lesson_id = ?', whereArgs: [lessonId]);
      return result.isNotEmpty;
    } catch (e) {
      if (kDebugMode) debugPrint('Error checking download: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAllDownloads() async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return [];
      return await db.query('downloads', orderBy: 'downloaded_at DESC');
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading downloads: $e');
      return [];
    }
  }

  Future<void> toggleDownload(String lessonId, String lessonTitle, String courseId, String content) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return;
      final existing = await db.query('downloads', where: 'lesson_id = ?', whereArgs: [lessonId]);
      if (existing.isNotEmpty) {
        await db.delete('downloads', where: 'lesson_id = ?', whereArgs: [lessonId]);
      } else {
        await db.insert('downloads', {
          'id': _uuid.v4(),
          'lesson_id': lessonId,
          'lesson_title': lessonTitle,
          'course_id': courseId,
          'content': content,
          'downloaded_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error toggling download: $e');
    }
  }

  Future<int> getDownloadSizeBytes() async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return 0;
      final result = await db.rawQuery('SELECT SUM(LENGTH(content)) as total FROM downloads');
      return (result.first['total'] as int?) ?? 0;
    } catch (e) {
      if (kDebugMode) debugPrint('Error calculating download size: $e');
      return 0;
    }
  }
}

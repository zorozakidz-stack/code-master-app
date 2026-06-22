import 'package:flutter/foundation.dart';
import '../datasources/local/database_helper.dart';
import 'package:uuid/uuid.dart';

class NotesRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<String?> getNote(String lessonId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return null;
      final result = await db.query('lesson_notes', where: 'lesson_id = ?', whereArgs: [lessonId]);
      if (result.isNotEmpty) return result.first['note_text'] as String?;
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading note: $e');
      return null;
    }
  }

  Future<void> saveNote(String lessonId, String noteText) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return;
      final existing = await db.query('lesson_notes', where: 'lesson_id = ?', whereArgs: [lessonId]);
      if (existing.isNotEmpty) {
        await db.update('lesson_notes', {'note_text': noteText, 'updated_at': DateTime.now().toIso8601String()},
            where: 'lesson_id = ?', whereArgs: [lessonId]);
      } else {
        await db.insert('lesson_notes', {
          'id': _uuid.v4(),
          'lesson_id': lessonId,
          'note_text': noteText,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving note: $e');
    }
  }

  Future<void> deleteNote(String lessonId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return;
      await db.delete('lesson_notes', where: 'lesson_id = ?', whereArgs: [lessonId]);
    } catch (e) {
      if (kDebugMode) debugPrint('Error deleting note: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAllNotes() async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return [];
      return await db.query('lesson_notes', orderBy: 'updated_at DESC');
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading notes: $e');
      return [];
    }
  }
}

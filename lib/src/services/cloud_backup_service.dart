import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/dependencies.dart';
import '../data/datasources/local/database_helper.dart';
import '../data/repositories/user_repository.dart';

class CloudBackupService {
  CloudBackupService._();
  static final CloudBackupService instance = CloudBackupService._();

  static const String _cloudBackupKey = 'cloud_backup_data';

  Future<Map<String, dynamic>> _collectBackupData() async {
    final user = await sl<UserRepository>().getUser();
    final db = await DatabaseHelper.instance.database;

    List<Map<String, dynamic>> completedLessons = [];
    List<Map<String, dynamic>> bookmarks = [];
    List<Map<String, dynamic>> notes = [];
    List<Map<String, dynamic>> progress = [];

    if (db != null) {
      try { completedLessons = await db.query('completed_lessons'); } catch (_) {}
      try { bookmarks = await db.query('bookmarks'); } catch (_) {}
      try { notes = await db.query('lesson_notes'); } catch (_) {}
      try { progress = await db.query('progress'); } catch (_) {}
    }

    final prefs = await SharedPreferences.getInstance();
    final settingsKeys = ['user_display_name', 'theme_mode', 'locale', 'font_size', 'tts_enabled', 'focus_mode', 'reading_mode'];
    final settings = <String, dynamic>{};
    for (final key in settingsKeys) {
      final val = prefs.get(key);
      if (val != null) settings[key] = val.toString();
    }

    return {
      'version': 1,
      'timestamp': DateTime.now().toIso8601String(),
      'user': {
        'name': user.name,
        'xp': user.xp,
        'level': user.level,
        'coins': user.coins,
        'streak': user.streak,
      },
      'completed_lessons': completedLessons,
      'bookmarks': bookmarks,
      'notes': notes,
      'progress': progress,
      'settings': settings,
    };
  }

  Future<bool> backupToCloud() async {
    try {
      final data = await _collectBackupData();
      final json = jsonEncode(data);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cloudBackupKey, json);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Cloud backup error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> restoreFromCloud() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_cloudBackupKey);
      if (json == null) return null;
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (e) {
      if (kDebugMode) debugPrint('Cloud restore error: $e');
      return null;
    }
  }

  Future<bool> applyBackupData(Map<String, dynamic> backupData) async {
    try {
      final userData = backupData['user'] as Map<String, dynamic>?;
      if (userData != null) {
        final prefs = await SharedPreferences.getInstance();
        if (userData['name'] != null) {
          await prefs.setString('user_display_name', userData['name'] as String);
        }
      }

      final completedLessons = backupData['completed_lessons'] as List<dynamic>?;
      final bookmarks = backupData['bookmarks'] as List<dynamic>?;
      final notes = backupData['notes'] as List<dynamic>?;

      final db = await DatabaseHelper.instance.database;
      if (db == null) return false;

      if (completedLessons != null) {
        await db.delete('completed_lessons');
        for (final item in completedLessons) {
          if (item is Map<String, dynamic> && item.containsKey('lesson_id')) {
            await db.insert('completed_lessons', item, conflictAlgorithm: ConflictAlgorithm.ignore);
          }
        }
      }

      if (bookmarks != null) {
        await db.delete('bookmarks');
        for (final item in bookmarks) {
          if (item is Map<String, dynamic> && item.containsKey('lesson_id')) {
            await db.insert('bookmarks', item, conflictAlgorithm: ConflictAlgorithm.ignore);
          }
        }
      }

      if (notes != null) {
        await db.delete('lesson_notes');
        for (final item in notes) {
          if (item is Map<String, dynamic> && item.containsKey('lesson_id')) {
            await db.insert('lesson_notes', item, conflictAlgorithm: ConflictAlgorithm.ignore);
          }
        }
      }

      final settings = backupData['settings'] as Map<String, dynamic>?;
      if (settings != null) {
        final prefs = await SharedPreferences.getInstance();
        for (final entry in settings.entries) {
          await prefs.setString(entry.key, entry.value.toString());
        }
      }

      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Apply backup error: $e');
      return false;
    }
  }

  Future<bool> hasCloudBackup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_cloudBackupKey);
    } catch (_) {
      return false;
    }
  }
}

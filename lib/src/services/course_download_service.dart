import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import '../data/datasources/local/database_helper.dart';

class CourseDownloadService {
  static final CourseDownloadService instance = CourseDownloadService._internal();
  factory CourseDownloadService() => instance;
  CourseDownloadService._internal();

  static const String _githubRaw = 'https://raw.githubusercontent.com';
  static const String _defaultOwner = 'YOUR_USERNAME';
  static const String _defaultRepo = 'code-master-courses';
  static const String _branch = 'main';

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String _repoOwner = _defaultOwner;
  String _repoName = _defaultRepo;

  String get repoOwner => _repoOwner;
  String get repoName => _repoName;

  void configure(String owner, String repo) {
    _repoOwner = owner;
    _repoName = repo;
  }

  String _getCourseUrl(String courseId) {
    return '$_githubRaw/$_repoOwner/$_repoName/$_branch/${courseId}_course.json';
  }

  Future<bool> isOnline() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  Future<String> getInstallSource() async {
    if (kIsWeb) return 'web';
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        const channel = MethodChannel('code_master/installer');
        final installer = await channel.invokeMethod<String>('getInstallerPackageName');
        if (installer == 'com.android.vending') return 'play_store';
      }
    } catch (_) {}
    return 'other';
  }

  Future<Map<String, dynamic>?> downloadCourse(String courseId) async {
    try {
      final url = _getCourseUrl(courseId);
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return data;
      } else {
        debugPrint('Download failed for $courseId: HTTP ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Download error for $courseId: $e');
      return null;
    }
  }

  Future<void> saveCourseToLocal(String courseId, Map<String, dynamic> courseData) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return;
      await db.insert(
        'downloaded_courses',
        {
          'course_id': courseId,
          'course_data': json.encode(courseData),
          'downloaded_at': DateTime.now().toIso8601String(),
          'source': 'github',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('Error saving course $courseId to local: $e');
    }
  }

  Future<Map<String, dynamic>?> getCourseFromLocal(String courseId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return null;
      final result = await db.query(
        'downloaded_courses',
        where: 'course_id = ?',
        whereArgs: [courseId],
        limit: 1,
      );
      if (result.isNotEmpty) {
        final data = json.decode(result.first['course_data'] as String) as Map<String, dynamic>;
        return data;
      }
    } catch (e) {
      debugPrint('Error loading course $courseId from local: $e');
    }
    return null;
  }

  Future<bool> isCourseDownloaded(String courseId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return false;
      final result = await db.query(
        'downloaded_courses',
        where: 'course_id = ?',
        whereArgs: [courseId],
        limit: 1,
      );
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> deleteCourse(String courseId) async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return;
      await db.delete(
        'downloaded_courses',
        where: 'course_id = ?',
        whereArgs: [courseId],
      );
    } catch (e) {
      debugPrint('Error deleting course $courseId: $e');
    }
  }

  Future<Map<String, dynamic>?> getCourseData(String courseId) async {
    final local = await getCourseFromLocal(courseId);
    if (local != null) return local;
    final online = await downloadCourse(courseId);
    if (online != null) {
      await saveCourseToLocal(courseId, online);
      return online;
    }
    return null;
  }
}

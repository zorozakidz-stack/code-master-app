import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../datasources/local/curriculum_local_data_source.dart';
import '../datasources/local/database_helper.dart';
import '../models/lesson_model.dart';
import '../models/exercise_model.dart';
import '../models/quiz_model.dart';

class LessonRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final CurriculumLocalDataSource _curriculumDataSource = CurriculumLocalDataSource();

  final List<LessonModel> _mockLessons = [
    LessonModel(id: 'l_py_1', courseId: 'c_python', title: 'مقدمة إلى Python', description: 'تعرف على لغة بايثون وأهميتها في عالم البرمجة اليوم.', content: 'بايثون هي لغة برمجة عالية المستوى، مفسرة، وتعتمد على الكائنات. تم تصميمها لتكون سهلة القراءة والكتابة.', codeExample: 'print("Hello, World!")', orderNumber: 1, durationMinutes: 5, xpReward: 10, isCompleted: 0, isNew: 0, createdAt: ''),
    LessonModel(id: 'l_py_2', courseId: 'c_python', title: 'المتغيرات وأنواع البيانات', description: 'كيفية تخزين البيانات والتعامل مع الأنواع المختلفة في بايثون.', content: 'في بايثون، لا تحتاج لتحديد نوع المتغير صراحة. الأنواع تشمل: الأعداد الصحيحة، النصوص، والأعداد العشرية.', codeExample: 'name = "Ahmed"\nage = 25', orderNumber: 2, durationMinutes: 10, xpReward: 15, isCompleted: 0, isNew: 0, createdAt: ''),
  ];

  Future<List<LessonModel>> getLessonsByCourse(String courseId) async {
    try {
      final lessons = await _curriculumDataSource.getLessonsByCourse(courseId);
      if (lessons.isNotEmpty) return lessons;
    } catch (e) {
      if (kDebugMode) print('Error loading lessons from JSON: $e');
    }

    final db = await _dbHelper.database;
    if (db == null) return _mockLessons.where((l) => l.courseId == courseId).toList();

    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'lessons',
        where: 'course_id = ?',
        whereArgs: [courseId],
        orderBy: 'order_number ASC',
      );
      if (maps.isNotEmpty) {
        return List.generate(maps.length, (i) => LessonModel.fromMap(maps[i]));
      }
    } catch (e) {
      if (kDebugMode) print('Error querying lessons table: $e');
    }
    return _mockLessons.where((l) => l.courseId == courseId).toList();
  }

  Future<LessonModel?> getLessonById(String id) async {
    try {
      final lessons = await _curriculumDataSource.getLessonsByCourseFromLessonId(id);
      if (lessons.isNotEmpty) {
        return lessons.where((l) => l.id == id).firstOrNull;
      }
    } catch (e) {
      if (kDebugMode) print('Error loading lesson from JSON: $e');
    }

    try {
      final db = await _dbHelper.database;
      if (db != null) {
        final List<Map<String, dynamic>> maps = await db.query(
          'lessons',
          where: 'id = ?',
          whereArgs: [id],
        );
        if (maps.isNotEmpty) {
          return LessonModel.fromMap(maps.first);
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error querying lesson by ID: $e');
    }
    
    try {
      return _mockLessons.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<ExerciseModel>> getExercisesByLesson(String lessonId) async {
    try {
      final exercises = await _curriculumDataSource.getExercisesByLesson(lessonId);
      if (exercises.isNotEmpty) return exercises;
    } catch (e) {
      if (kDebugMode) print('Error loading exercises from JSON: $e');
    }

    try {
      final db = await _dbHelper.database;
      if (db != null) {
        final List<Map<String, dynamic>> maps = await db.query(
          'exercises',
          where: 'lesson_id = ?',
          whereArgs: [lessonId],
          orderBy: 'order_number ASC',
        );
        return List.generate(maps.length, (i) => ExerciseModel.fromMap(maps[i]));
      }
    } catch (e) {
      if (kDebugMode) print('Error querying exercises table: $e');
    }
    return [];
  }

  Future<List<QuizModel>> getQuizzesByLesson(String lessonId) async {
    try {
      final quizzes = await _curriculumDataSource.getQuizzesByLesson(lessonId);
      if (quizzes.isNotEmpty) return quizzes;
    } catch (e) {
      if (kDebugMode) print('Error loading quizzes from JSON: $e');
    }

    try {
      final db = await _dbHelper.database;
      if (db != null) {
        final List<Map<String, dynamic>> maps = await db.query(
          'quizzes',
          where: 'lesson_id = ?',
          whereArgs: [lessonId],
          orderBy: 'order_number ASC',
        );
        return List.generate(maps.length, (i) => QuizModel.fromMap(maps[i]));
      }
    } catch (e) {
      if (kDebugMode) print('Error querying quizzes table: $e');
    }
    return [];
  }

  Future<void> completeLesson(String lessonId) async {
    bool saved = false;
    try {
      final db = await _dbHelper.database;
      if (db != null) {
        await db.update(
          'lessons',
          {'is_completed': 1},
          where: 'id = ?',
          whereArgs: [lessonId],
        );
        saved = true;
      }
    } catch (e) {
      if (kDebugMode) print('Error completing lesson in DB: $e');
    }
    if (!saved) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final list = prefs.getStringList('completed_lessons') ?? [];
        if (!list.contains(lessonId)) {
          list.add(lessonId);
          await prefs.setStringList('completed_lessons', list);
        }
      } catch (e) {
        if (kDebugMode) print('Error completing lesson in SP: $e');
      }
    }
  }

  Future<Map<String, int>> getCompletedLessonCountByCourse() async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return {};
      final result = await db.rawQuery(
        'SELECT course_id, COUNT(*) as cnt FROM lessons WHERE is_completed = 1 GROUP BY course_id',
      );
      final map = <String, int>{};
      for (final row in result) {
        map[row['course_id'] as String] = (row['cnt'] as int?) ?? 0;
      }
      return map;
    } catch (e) {
      if (kDebugMode) debugPrint('Error counting completed lessons by course: $e');
      return {};
    }
  }

  Future<int> getCompletedLessonCount() async {
    try {
      final db = await _dbHelper.database;
      if (db == null) return 0;
      final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM lessons WHERE is_completed = 1');
      return (result.isNotEmpty ? result.first['cnt'] as int? : 0) ?? 0;
    } catch (e) {
      if (kDebugMode) print('Error counting completed lessons: $e');
      return 0;
    }
  }

  Future<void> markLessonAsAccessed(String lessonId) async {
    try {
      final db = await _dbHelper.database;
      if (db != null) {
        await db.update(
          'lessons',
          {'last_accessed_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [lessonId],
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error marking lesson accessed: $e');
    }
  }

  Future<List<LessonModel>> getLastLessons(int limit) async {
    try {
      final db = await _dbHelper.database;
      if (db != null) {
        final List<Map<String, dynamic>> maps = await db.query(
          'lessons',
          where: 'last_accessed_at IS NOT NULL',
          orderBy: 'last_accessed_at DESC',
          limit: limit,
        );
        return List.generate(maps.length, (i) => LessonModel.fromMap(maps[i]));
      }
    } catch (e) {
      if (kDebugMode) print('Error getting last lessons: $e');
    }
    return [];
  }

  Future<void> solveExercise(String exerciseId) async {
    try {
      final db = await _dbHelper.database;
      if (db != null) {
        await db.update(
          'exercises',
          {'is_solved': 1},
          where: 'id = ?',
          whereArgs: [exerciseId],
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error solving exercise: $e');
    }
  }

  Future<bool> submitQuizAnswer(String quizId, String answer) async {
    try {
      final db = await _dbHelper.database;
      if (db != null) {
        final List<Map<String, dynamic>> maps = await db.query(
          'quizzes',
          where: 'id = ?',
          whereArgs: [quizId],
        );
        if (maps.isNotEmpty) {
          return maps.first['correct_option'] == answer;
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error submitting quiz answer: $e');
    }
    return false;
  }
}

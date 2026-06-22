import '../datasources/local/database_helper.dart';
import '../models/progress_model.dart';

class ProgressRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ProgressModel>> getAllProgress() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    
    final List<Map<String, dynamic>> maps = await db.query('progress');
    return List.generate(maps.length, (i) => ProgressModel.fromMap(maps[i]));
  }

  Future<ProgressModel?> getProgressForLanguage(String language) async {
    final db = await _dbHelper.database;
    if (db == null) return null;

    final List<Map<String, dynamic>> maps = await db.query(
      'progress',
      where: 'language = ?',
      whereArgs: [language],
    );
    if (maps.isNotEmpty) {
      return ProgressModel.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateProgress(ProgressModel progress) async {
    final db = await _dbHelper.database;
    if (db == null) return;

    await db.update(
      'progress',
      progress.toMap(),
      where: 'id = ?',
      whereArgs: [progress.id],
    );
  }

  Future<void> completeLesson(String language, String lessonTitle) async {
    final progress = await getProgressForLanguage(language);
    if (progress != null) {
      final newCompleted = progress.lessonsCompleted + 1;
      final newPercent = (newCompleted / progress.totalLessons) * 100;
      await updateProgress(progress.copyWith(
        lessonsCompleted: newCompleted,
        progressPercent: newPercent,
        lastLessonTitle: lessonTitle,
        updatedAt: DateTime.now().toIso8601String(),
      ));
    }
  }
}

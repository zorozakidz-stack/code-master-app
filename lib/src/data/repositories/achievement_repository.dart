import '../../data/datasources/local/database_helper.dart';
import '../models/achievement_model.dart';

class AchievementRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<AchievementModel>> getAllAchievements() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    
    final List<Map<String, dynamic>> maps = await db.query('achievements');
    return List.generate(maps.length, (i) => AchievementModel.fromMap(maps[i]));
  }

  Future<List<AchievementModel>> getUnlockedAchievements() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    
    final List<Map<String, dynamic>> maps = await db.query(
      'achievements',
      where: 'is_unlocked = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => AchievementModel.fromMap(maps[i]));
  }

  Future<List<AchievementModel>> getLockedAchievements() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    
    final List<Map<String, dynamic>> maps = await db.query(
      'achievements',
      where: 'is_unlocked = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => AchievementModel.fromMap(maps[i]));
  }

  Future<void> unlockAchievement(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    
    await db.update(
      'achievements',
      {
        'is_unlocked': 1,
        'unlocked_at': DateTime.now().toIso8601String(),
        'progress': 1.0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateProgress(String id, double progress) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    
    // تأكد من أن نسبة التقدم بين 0 و 1
    final safeProgress = progress.clamp(0.0, 1.0);
    
    await db.update(
      'achievements',
      {
        'progress': safeProgress,
        'is_unlocked': safeProgress >= 1.0 ? 1 : 0,
        'unlocked_at': safeProgress >= 1.0 ? DateTime.now().toIso8601String() : null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../config/dependencies.dart';
import '../data/datasources/local/database_helper.dart';
import '../data/models/achievement_model.dart';
import '../data/repositories/achievement_repository.dart';
import '../presentation/widgets/achievement_unlock_dialog.dart';

class AchievementService {
  static final AchievementService instance = AchievementService._internal();
  factory AchievementService() => instance;
  AchievementService._internal();

  final _repo = sl<AchievementRepository>();

  static const _milestones = [
    ('first_lesson', 'الدرس الأول', 'إكمال أول درس في التطبيق', 'book_3_fill', '#4CAF50', 1),
    ('five_lessons', '5 دروس', 'إكمال 5 دروس في التطبيق', 'book_3_fill', '#2196F3', 5),
    ('ten_lessons', '10 دروس', 'إكمال 10 دروس في التطبيق', 'flashlight_fill', '#FF9800', 10),
    ('twentyfive_lessons', '25 درس', 'إكمال 25 درس في التطبيق', 'star_fill', '#9C27B0', 25),
    ('fifty_lessons', '50 درس', 'إكمال 50 درس في التطبيق', 'vip_crown_fill', '#FFD700', 50),
    ('first_course', 'المسار الأول', 'إكمال أول مسار تعليمي كامل', 'flag_2_fill', '#E91E63', 1),
  ];

  Future<List<AchievementModel>> getAll() => _repo.getAllAchievements();

  Future<AchievementModel?> _ensureAchievement(String id, String title, String desc, String icon, String colorHex) async {
    try {
      final all = await _repo.getAllAchievements();
      final existing = all.where((a) => a.id == id).toList();
      if (existing.isNotEmpty) return existing.first;

      final db = await DatabaseHelper.instance.database;
      if (db == null) return null;
      await db.insert('achievements', {
        'id': id,
        'user_id': 'default_user',
        'title': title,
        'description': desc,
        'icon_name': icon,
        'color_hex': colorHex,
        'is_unlocked': 0,
        'unlocked_at': '',
        'progress': 0.0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      return AchievementModel(
        id: id,
        title: title,
        description: desc,
        iconName: icon,
        colorHex: colorHex,
        isUnlocked: false,
        progress: 0.0,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> checkLessonMilestones(int totalLessons, BuildContext context) async {
    for (final (id, title, desc, icon, colorHex, threshold) in _milestones) {
      final achievement = await _ensureAchievement(id, title, desc, icon, colorHex);
      if (achievement == null || achievement.isUnlocked) continue;
      if (totalLessons >= threshold) {
        await _repo.unlockAchievement(id);
        final updated = achievement.copyWith(isUnlocked: true, progress: 1.0);
        if (context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AchievementUnlockDialog(achievement: updated),
          );
        }
      }
    }
  }

  Future<void> checkStreakMilestone(int currentStreak, BuildContext context) async {
    if (currentStreak >= 7) {
      final achievement = await _ensureAchievement('streak_7', '🔥 7 أيام متتالية', 'الحفاظ على سلسلة التعلم لمدة 7 أيام متواصلة.', 'fire_fill', '#FF8C00');
      if (achievement != null && !achievement.isUnlocked) {
        await _repo.unlockAchievement('streak_7');
        final updated = achievement.copyWith(isUnlocked: true, progress: 1.0);
        if (context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AchievementUnlockDialog(achievement: updated),
          );
        }
      }
    }
  }
}

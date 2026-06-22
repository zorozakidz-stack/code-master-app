import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class DatabaseSeeder {
  static Future<void> seedDatabase(Database db) async {
    try {
      debugPrint('🌱 STARTING DATABASE SEEDING...');

      final existingUsers = await db.query('users', where: 'id = ?', whereArgs: ['default_user']);
      if (existingUsers.isEmpty) {
        await db.insert('users', {
          'id': 'default_user',
          'name': 'مبرمج كود ماستر',
          'username': '@guest',
          'email': 'guest@codemaster.com',
          'level': 1,
          'xp': 0,
          'coins': 100,
          'streak': 0,
          'last_active_date': DateTime.now().toIso8601String(),
          'avatar_selected': 'avatar_1',
          'theme_selected': 'dark',
          'created_at': DateTime.now().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }

      final existingAchievements = await db.query('achievements');
      if (existingAchievements.isEmpty) {
        final List<Map<String, dynamic>> achievements = [
          {'id': 'legend_codemaster', 'user_id': 'default_user', 'title': '👑 أسطورة Code Master', 'description': 'إكمال 5 مسارات كاملة في التطبيق.', 'icon_name': 'vip_crown_fill', 'color_hex': '#FFD700', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'challenge_conqueror', 'user_id': 'default_user', 'title': '🔥 قاهر التحديات', 'description': 'الفوز بـ 10 بطولات وتحديات برمجية.', 'icon_name': 'sword_fill', 'color_hex': '#FF0000', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'knowledge_encyclopedia', 'user_id': 'default_user', 'title': '📚 موسوعة المعرفة', 'description': 'إكمال 1000 درس تعليمي داخل التطبيق.', 'icon_name': 'book_3_fill', 'color_hex': '#8B4513', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'fast_learner', 'user_id': 'default_user', 'title': '⚡ سريع التعلم', 'description': 'إنهاء 10 دروس تعليمية في يوم واحد.', 'icon_name': 'flashlight_fill', 'color_hex': '#FFFF00', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'accurate_shooter', 'user_id': 'default_user', 'title': '🎯 دقيق التصويب', 'description': 'اجتياز 10 اختبارات بدون أي خطأ (100%).', 'icon_name': 'target_fill', 'color_hex': '#008000', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'world_first', 'user_id': 'default_user', 'title': '🥇 الأول عالمياً', 'description': 'المركز الأول في التصنيف العالمي الشهري.', 'icon_name': 'medal_fill', 'color_hex': '#FFD700', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'world_second', 'user_id': 'default_user', 'title': '🥈 الوصيف العالمي', 'description': 'المركز الثاني في التصنيف العالمي الشهري.', 'icon_name': 'medal_fill', 'color_hex': '#C0C0C0', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'world_third', 'user_id': 'default_user', 'title': '🥉 الثالث عالمياً', 'description': 'المركز الثالث في التصنيف العالمي الشهري.', 'icon_name': 'medal_fill', 'color_hex': '#CD7F32', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'local_first', 'user_id': 'default_user', 'title': '🌟 الأول محلياً', 'description': 'المركز الأول في تصنيف دولتك.', 'icon_name': 'flag_2_fill', 'color_hex': '#00FF00', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'friend_first', 'user_id': 'default_user', 'title': '💎 الأول بين الأصدقاء', 'description': 'المركز الأول في قائمة الأصدقاء.', 'icon_name': 'user_heart_fill', 'color_hex': '#FF69B4', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'streak_7', 'user_id': 'default_user', 'title': '🔥 7 أيام متتالية', 'description': 'الحفاظ على سلسلة التعلم لمدة 7 أيام متواصلة.', 'icon_name': 'fire_fill', 'color_hex': '#FF8C00', 'is_unlocked': 1, 'unlocked_at': DateTime.now().toIso8601String(), 'progress': 1.0},
          {'id': 'streak_30', 'user_id': 'default_user', 'title': '🔥🔥 30 يوماً متتالياً', 'description': 'الحفاظ على سلسلة التعلم لمدة 30 يوماً متواصلة.', 'icon_name': 'fire_fill', 'color_hex': '#FF0000', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'streak_100', 'user_id': 'default_user', 'title': '🔥🔥🔥 100 يوم متتالٍ', 'description': 'الحفاظ على سلسلة التعلم لمدة 100 يوم متواصلة.', 'icon_name': 'fire_fill', 'color_hex': '#800080', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'morning_bird', 'user_id': 'default_user', 'title': '🌅 طائر الصباح', 'description': 'إكمال 10 دروس قبل الساعة 8 صباحاً.', 'icon_name': 'sun_fill', 'color_hex': '#FFA500', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'night_owl', 'user_id': 'default_user', 'title': '🦉 بومة الليل', 'description': 'إكمال 10 دروس بعد منتصف الليل.', 'icon_name': 'moon_fill', 'color_hex': '#191970', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'python_master', 'user_id': 'default_user', 'title': '🐍 سيد Python', 'description': 'إكمال مسار لغة بايثون كاملاً بنجاح.', 'icon_name': 'python_fill', 'color_hex': '#2E8B57', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'javascript_master', 'user_id': 'default_user', 'title': '📜 سيد JavaScript', 'description': 'إكمال مسار جافا سكريبت كاملاً بنجاح.', 'icon_name': 'javascript_fill', 'color_hex': '#F7DF1E', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'cyber_expert', 'user_id': 'default_user', 'title': '🛡️ خبير أمن سيبراني', 'description': 'إكمال 3 مسارات في مجالات الأمن السيبراني.', 'icon_name': 'shield_keyhole_fill', 'color_hex': '#B22222', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'game_maker', 'user_id': 'default_user', 'title': '🎮 صانع ألعاب', 'description': 'إكمال مسارات Unity و Godot و Unreal.', 'icon_name': 'gamepad_fill', 'color_hex': '#9370DB', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'tech_entrepreneur', 'user_id': 'default_user', 'title': '💰 رائد أعمال تقني', 'description': 'إكمال مسار الربح من البرمجة والعمل الحر.', 'icon_name': 'briefcase_fill', 'color_hex': '#DAA520', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'first_lesson', 'user_id': 'default_user', 'title': 'الدرس الأول', 'description': 'إكمال أول درس في التطبيق.', 'icon_name': 'book_3_fill', 'color_hex': '#4CAF50', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'five_lessons', 'user_id': 'default_user', 'title': '5 دروس', 'description': 'إكمال 5 دروس في التطبيق.', 'icon_name': 'book_3_fill', 'color_hex': '#2196F3', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'ten_lessons', 'user_id': 'default_user', 'title': '10 دروس', 'description': 'إكمال 10 دروس في التطبيق.', 'icon_name': 'flashlight_fill', 'color_hex': '#FF9800', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'twentyfive_lessons', 'user_id': 'default_user', 'title': '25 درس', 'description': 'إكمال 25 درس في التطبيق.', 'icon_name': 'star_fill', 'color_hex': '#9C27B0', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'fifty_lessons', 'user_id': 'default_user', 'title': '50 درس', 'description': 'إكمال 50 درس في التطبيق.', 'icon_name': 'vip_crown_fill', 'color_hex': '#FFD700', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
          {'id': 'first_course', 'user_id': 'default_user', 'title': 'المسار الأول', 'description': 'إكمال أول مسار تعليمي كامل.', 'icon_name': 'flag_2_fill', 'color_hex': '#E91E63', 'is_unlocked': 0, 'unlocked_at': '', 'progress': 0.0},
        ];
        for (var a in achievements) {
          await db.insert('achievements', a, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      final existingShopItems = await db.query('shop_items');
      if (existingShopItems.isEmpty) {
        await db.insert('shop_items', {'id': 'streak_freeze', 'item_name': 'تجميد السلسلة', 'item_type': 'powerup', 'price': 50, 'is_owned': 0, 'is_active': 0});
      }

      debugPrint('✅ Database seeding completed successfully.');
    } catch (e) {
      debugPrint('❌ Database seeding error: $e');
    }
  }
}

import 'package:flutter/foundation.dart';
import '../datasources/local/database_helper.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<UserModel> getUser() async {
    if (kIsWeb) {
      return UserModel(
        id: 'web_user',
        name: 'أحمد ياسين (Web View)',
        username: '@ahmed_web',
        email: 'web@codemaster.com',
        level: 7,
        xp: 1250,
        coins: 2450,
        streak: 7,
        lastActiveDate: DateTime.now().toIso8601String(),
        avatarSelected: 'avatar_1',
        themeSelected: 'dark',
        createdAt: DateTime.now().toIso8601String(),
      );
    }

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db!.query('users');
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    throw Exception('No user found in database');
  }

  Future<void> updateUser(UserModel user) async {
    if (kIsWeb) return;
    final db = await _dbHelper.database;
    await db!.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> addXP(int amount) async {
    final user = await getUser();
    final newXP = user.xp + amount;
    final newLevel = 1 + (newXP ~/ 100);
    await updateUser(user.copyWith(xp: newXP, level: newLevel));
  }

  Future<void> addCoins(int amount) async {
    final user = await getUser();
    await updateUser(user.copyWith(coins: user.coins + amount));
  }

  Future<void> updateStreak(String todayDate) async {
    final user = await getUser();
    await updateUser(user.copyWith(streak: user.streak + 1, lastActiveDate: todayDate));
  }

  Future<void> setPremium(bool value) async {
    final user = await getUser();
    await updateUser(user.copyWith(isPremium: value));
  }

  Future<bool> isPremium() async {
    try {
      final user = await getUser();
      return user.isPremium;
    } catch (_) {
      return false;
    }
  }
}

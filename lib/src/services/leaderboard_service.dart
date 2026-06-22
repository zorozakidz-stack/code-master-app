import 'package:flutter/foundation.dart';
import '../config/dependencies.dart';
import '../data/datasources/local/database_helper.dart';
import '../data/repositories/user_repository.dart';

class LeaderboardEntry {
  final int rank;
  final String name;
  final int xp;
  final int level;
  final bool isCurrentUser;

  LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.xp,
    required this.level,
    this.isCurrentUser = false,
  });
}

class LeaderboardService {
  LeaderboardService._();
  static final LeaderboardService instance = LeaderboardService._();

  static const List<Map<String, dynamic>> _mockUsers = [
    {'name': 'ياسين أحمد', 'level': 42},
    {'name': 'سارة محمد', 'level': 38},
    {'name': 'عمر خالد', 'level': 35},
    {'name': 'نورا علي', 'level': 31},
    {'name': 'أحمد حسن', 'level': 28},
    {'name': 'مريم سعيد', 'level': 25},
    {'name': 'خالد عمر', 'level': 22},
    {'name': 'لينا جمال', 'level': 19},
    {'name': 'سامي عبدالله', 'level': 17},
    {'name': 'هدى فؤاد', 'level': 14},
    {'name': 'زيدان ناصر', 'level': 12},
    {'name': 'رنا إبراهيم', 'level': 10},
    {'name': 'بسام طارق', 'level': 8},
    {'name': 'داليا يوسف', 'level': 6},
    {'name': 'مازن شريف', 'level': 4},
  ];

  int _xpForLevel(int level) => level * level * 50 + level * 100;

  Future<List<LeaderboardEntry>> getLeaderboard() async {
    try {
      final db = await DatabaseHelper.instance.database;
      int currentXp = 0;
      String currentName = 'مستخدم';
      int currentLevel = 1;

      if (db != null) {
        final user = await sl<UserRepository>().getUser();
        currentXp = user.xp;
        currentName = user.name;
        currentLevel = user.level;
      }

      final List<LeaderboardEntry> entries = [];
      for (int i = 0; i < _mockUsers.length; i++) {
        final mock = _mockUsers[i];
        final mockXp = _xpForLevel((mock['level'] as int));
        entries.add(LeaderboardEntry(
          rank: 0,
          name: mock['name'] as String,
          xp: mockXp,
          level: mock['level'] as int,
          isCurrentUser: false,
        ));
      }

      entries.add(LeaderboardEntry(
        rank: 0,
        name: currentName,
        xp: currentXp,
        level: currentLevel,
        isCurrentUser: true,
      ));

      entries.sort((a, b) => b.xp.compareTo(a.xp));

      final List<LeaderboardEntry> result = [];
      for (int i = 0; i < entries.length; i++) {
        result.add(LeaderboardEntry(
          rank: i + 1,
          name: entries[i].name,
          xp: entries[i].xp,
          level: entries[i].level,
          isCurrentUser: entries[i].isCurrentUser,
        ));
      }

      return result;
    } catch (e) {
      if (kDebugMode) debugPrint('Leaderboard error: $e');
      return [];
    }
  }
}

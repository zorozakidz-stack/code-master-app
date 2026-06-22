import 'package:shared_preferences/shared_preferences.dart';
import '../data/repositories/user_repository.dart';
import '../config/dependencies.dart';

class StreakService {
  static final StreakService instance = StreakService._internal();
  factory StreakService() => instance;
  StreakService._internal();

  UserRepository get _userRepository => sl<UserRepository>();

  Future<int> getCurrentStreak() async {
    try {
      final user = await _userRepository.getUser();
      return user.streak;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getBestStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('best_streak') ?? 0;
  }

  Future<bool> hasStudiedToday() async {
    try {
      final user = await _userRepository.getUser();
      if (user.lastActiveDate.isEmpty) return false;
      final lastDate = DateTime.parse(user.lastActiveDate);
      final now = DateTime.now();
      return lastDate.year == now.year && lastDate.month == now.month && lastDate.day == now.day;
    } catch (e) {
      return false;
    }
  }

  Future<void> checkAndUpdateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayStr = DateTime(now.year, now.month, now.day).toIso8601String();

    try {
      final user = await _userRepository.getUser();
      final lastActiveStr = user.lastActiveDate;

      if (lastActiveStr.isEmpty) {
        await _userRepository.updateStreak(todayStr);
        await prefs.setInt('best_streak', 1);
        await prefs.setInt('streak_freeze_count', 1);
        return;
      }

      final lastActiveDate = DateTime.parse(lastActiveStr);
      final todayDate = DateTime(now.year, now.month, now.day);
      final difference = todayDate.difference(lastActiveDate).inDays;

      if (difference == 0) {
        return;
      } else if (difference == 1) {
        await _userRepository.updateStreak(todayStr);
        final newStreak = user.streak + 1;
        await _checkBestStreak(newStreak);
        await _userRepository.addCoins(5);
        await _userRepository.addXP(10);
        await _checkStreakMilestones(newStreak, prefs);
      } else {
        int freezes = prefs.getInt('streak_freeze_count') ?? 0;
        if (freezes > 0 && difference == 2) {
          await prefs.setInt('streak_freeze_count', freezes - 1);
          await _userRepository.updateStreak(todayStr);
        } else {
          await _userRepository.updateUser(user.copyWith(streak: 1, lastActiveDate: todayStr));
        }
      }
    } catch (e) {
      final userExists = prefs.containsKey('best_streak');
      if (!userExists) {
        await prefs.setInt('best_streak', 1);
        await prefs.setInt('streak_freeze_count', 1);
      }
    }
  }

  Future<void> _checkStreakMilestones(int streak, SharedPreferences prefs) async {
    if (streak == 7) {
      final claimed = prefs.getBool('streak_bonus_7') ?? false;
      if (!claimed) {
        await _userRepository.addCoins(10);
        await prefs.setBool('streak_bonus_7', true);
      }
    } else if (streak == 30) {
      final claimed = prefs.getBool('streak_bonus_30') ?? false;
      if (!claimed) {
        await _userRepository.addCoins(20);
        await prefs.setBool('streak_bonus_30', true);
      }
    }
  }

  Future<void> _checkBestStreak(int current) async {
    final prefs = await SharedPreferences.getInstance();
    int best = prefs.getInt('best_streak') ?? 0;
    if (current > best) {
      await prefs.setInt('best_streak', current);
    }
  }

  Future<void> resetStreak() async {
    try {
      final user = await _userRepository.getUser();
      await _userRepository.updateUser(user.copyWith(streak: 0));
    } catch (e) {
      // ignore
    }
  }

  Future<bool> isStreakInDanger() async {
    if (await hasStudiedToday()) return false;
    return DateTime.now().hour >= 20;
  }

  Future<int> getStreakFreezeCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('streak_freeze_count') ?? 0;
  }

  Future<bool> buyStreakFreeze(int price) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final user = await _userRepository.getUser();
      if (user.coins >= price) {
        await _userRepository.updateUser(user.copyWith(coins: user.coins - price));
        int currentFreezes = prefs.getInt('streak_freeze_count') ?? 0;
        await prefs.setInt('streak_freeze_count', currentFreezes + 1);
        return true;
      }
    } catch (e) {
      // ignore
    }
    return false;
  }
}

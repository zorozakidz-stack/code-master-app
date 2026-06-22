import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/theme.dart';
import '../config/dependencies.dart';
import '../data/repositories/user_repository.dart';

class DailyRewardService {
  static final DailyRewardService instance = DailyRewardService._internal();
  factory DailyRewardService() => instance;
  DailyRewardService._internal();

  static const _lastLoginKey = 'last_login_date';
  static const _dailyLessonCountKey = 'daily_lesson_count';
  static const _dailyLessonDateKey = 'daily_lesson_date';
  static const _dailyGiftClaimedKey = 'daily_gift_claimed';

  Future<bool> shouldShowLoginReward() async {
    final prefs = await SharedPreferences.getInstance();
    final lastLogin = prefs.getString(_lastLoginKey);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (lastLogin == today) return false;
    await prefs.setString(_lastLoginKey, today);
    return true;
  }

  Future<void> claimLoginReward() async {
    await sl<UserRepository>().addCoins(5);
    await sl<UserRepository>().addXP(10);
  }

  Future<void> incrementDailyLessonCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_dailyLessonDateKey);

    if (savedDate != today) {
      await prefs.setString(_dailyLessonDateKey, today);
      await prefs.setInt(_dailyLessonCountKey, 1);
      await prefs.setBool(_dailyGiftClaimedKey, false);
    } else {
      final count = prefs.getInt(_dailyLessonCountKey) ?? 0;
      await prefs.setInt(_dailyLessonCountKey, count + 1);
    }
  }

  Future<bool> shouldShowDailyGift() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_dailyLessonDateKey);
    if (savedDate != today) return false;

    final count = prefs.getInt(_dailyLessonCountKey) ?? 0;
    final claimed = prefs.getBool(_dailyGiftClaimedKey) ?? false;
    return count >= 3 && !claimed;
  }

  Future<void> claimDailyGift() async {
    await sl<UserRepository>().addCoins(20);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyGiftClaimedKey, true);
  }
}

class DailyRewardDialog extends StatelessWidget {
  final String title;
  final String description;
  final String rewardText;
  final IconData icon;
  final VoidCallback onClaim;

  const DailyRewardDialog({
    super.key,
    required this.title,
    required this.description,
    required this.rewardText,
    required this.icon,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.all(32),
      title: Column(
        children: [
          Icon(icon, color: AppTheme.accentGold, size: 80),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(rewardText, style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      actions: [
        Center(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                onClaim();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('استلام! 🎉', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }
}

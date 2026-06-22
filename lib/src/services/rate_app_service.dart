import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/theme.dart';
import '../data/datasources/local/database_helper.dart';

class RateAppService {
  static final RateAppService instance = RateAppService._internal();
  factory RateAppService() => instance;
  RateAppService._internal();

  Future<bool> shouldShowRateDialog() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.getBool('rate_app_dont_show') == true) return false;

    final remindLater = prefs.getString('rate_app_remind_later');
    if (remindLater != null) {
      final remindDate = DateTime.tryParse(remindLater);
      if (remindDate != null && remindDate.isAfter(DateTime.now())) return false;
    }

    final completedLessons = await _getCompletedLessonCount();
    if (completedLessons >= 5) return true;

    final installDateStr = prefs.getString('install_date');
    if (installDateStr != null) {
      final installDate = DateTime.tryParse(installDateStr);
      if (installDate != null) {
        final daysSinceInstall = DateTime.now().difference(installDate).inDays;
        if (daysSinceInstall >= 3) return true;
      }
    }

    return false;
  }

  Future<int> _getCompletedLessonCount() async {
    final db = await DatabaseHelper.instance.database;
    if (db == null) return 0;
    try {
      final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM lessons WHERE is_completed = 1');
      return (result.isNotEmpty ? result.first['cnt'] as int? : 0) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> markDontShow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rate_app_dont_show', true);
    await prefs.remove('rate_app_remind_later');
  }

  Future<void> markRemindLater() async {
    final prefs = await SharedPreferences.getInstance();
    final remindDate = DateTime.now().add(const Duration(hours: 24));
    await prefs.setString('rate_app_remind_later', remindDate.toIso8601String());
  }

  Future<void> openStore() async {
    const url = 'https://play.google.com/store/apps/details?id=com.codemaster.app';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void showRateDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: Column(
          children: [
            const Icon(Remix.star_fill, color: AppTheme.accentGold, size: 64),
            const SizedBox(height: 16),
            const Text('قيّم التطبيق', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'إذا أعجبك التطبيق، ساعدنا بتقييمه على المتجر! دعمك يساعدنا في تحسين التطبيق وتقديم محتوى أفضل.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
        ),
        actions: [
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await openStore();
                    if (ctx.mounted) Navigator.pop(ctx);
                    await markDontShow();
                  },
                  icon: const Icon(Remix.star_fill, size: 20),
                  label: const Text('تقييم الآن', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await markRemindLater();
                  },
                  child: const Text('ذكرني لاحقاً', style: TextStyle(color: Colors.white54)),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await markDontShow();
                  },
                  child: const Text('لا، شكراً', style: TextStyle(color: Colors.white38)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../data/datasources/local/database_helper.dart';

class StarService {
  static final StarService instance = StarService._();
  StarService._();

  static const String _starsKey = 'star_balance';
  static const String _lastResetKey = 'star_last_reset_date';
  static const int maxStars = 3;

  Future<int> getStarBalance() async {
    final prefs = await SharedPreferences.getInstance();
    await _checkDailyReset(prefs);
    return prefs.getInt(_starsKey) ?? 0;
  }

  Future<bool> canEarnStars() async {
    final balance = await getStarBalance();
    return balance < maxStars;
  }

  Future<void> earnStar({String source = 'ad_watch'}) async {
    final prefs = await SharedPreferences.getInstance();
    await _checkDailyReset(prefs);
    int current = prefs.getInt(_starsKey) ?? 0;
    if (current >= maxStars) return;
    current++;
    await prefs.setInt(_starsKey, current);
    await _recordTransaction('earn', 1, 'مشاهدة إعلان - $source');
  }

  Future<bool> useStars(int count, {String reason = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    await _checkDailyReset(prefs);
    int current = prefs.getInt(_starsKey) ?? 0;
    if (current < count) return false;
    current -= count;
    await prefs.setInt(_starsKey, current);
    await _recordTransaction('spend', count, reason);
    return true;
  }

  Future<void> _checkDailyReset(SharedPreferences prefs) async {
    final lastReset = prefs.getString(_lastResetKey);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (lastReset != today) {
      await prefs.setInt(_starsKey, 0);
      await prefs.setString(_lastResetKey, today);
    }
  }

  Future<void> _recordTransaction(String type, int amount, String reason) async {
    try {
      final db = await DatabaseHelper.instance.database;
      if (db == null) return;
      await db.insert('star_history', {
        'id': const Uuid().v4(),
        'type': type,
        'amount': amount,
        'reason': reason,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Star transaction record error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    try {
      final db = await DatabaseHelper.instance.database;
      if (db == null) return [];
      return await db.query('star_history', orderBy: 'created_at DESC', limit: 100);
    } catch (e) {
      if (kDebugMode) debugPrint('Star history error: $e');
      return [];
    }
  }
}

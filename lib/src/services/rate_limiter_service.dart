import 'dart:collection';
import 'package:shared_preferences/shared_preferences.dart';

class RateLimiterService {
  static final RateLimiterService instance = RateLimiterService._();
  RateLimiterService._();

  final _cache = HashMap<String, List<DateTime>>();

  Future<bool> checkRateLimit(String action, {int maxAttempts = 10, Duration window = const Duration(minutes: 1)}) async {
    final now = DateTime.now();
    final timestamps = _cache.putIfAbsent(action, () => []);

    timestamps.removeWhere((t) => now.difference(t) > window);
    _cache[action] = timestamps;

    if (timestamps.length >= maxAttempts) return false;

    timestamps.add(now);
    return true;
  }

  Future<bool> isActionAllowed(String key, {int maxPerDay = 5}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final stored = prefs.getString('rate_${key}_$today') ?? '0';
    final count = int.tryParse(stored) ?? 0;

    if (count >= maxPerDay) return false;

    await prefs.setString('rate_${key}_$today', (count + 1).toString());
    return true;
  }
}

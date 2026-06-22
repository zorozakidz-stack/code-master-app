import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SecurityService {
  static final SecurityService instance = SecurityService._internal();
  factory SecurityService() => instance;
  SecurityService._internal();

  String _generateKey() {
    return 'code_master_secure_2024';
  }

  String encrypt(String data) {
    final key = _generateKey();
    final bytes = utf8.encode(data);
    final keyBytes = utf8.encode(key);
    final result = List<int>.generate(bytes.length, (i) => bytes[i] ^ keyBytes[i % keyBytes.length]);
    return base64UrlEncode(result);
  }

  String decrypt(String encrypted) {
    try {
      final key = _generateKey();
      final bytes = base64Decode(encrypted);
      final keyBytes = utf8.encode(key);
      final result = List<int>.generate(bytes.length, (i) => bytes[i] ^ keyBytes[i % keyBytes.length]);
      return utf8.decode(result);
    } catch (_) {
      return encrypted;
    }
  }

  String sanitizeInput(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .trim();
  }

  bool containsMaliciousContent(String input) {
    final patterns = [
      RegExp(r'<script[^>]*>', caseSensitive: false),
      RegExp(r'javascript:', caseSensitive: false),
      RegExp(r'on\w+\s*=', caseSensitive: false),
      RegExp(r'<iframe[^>]*>', caseSensitive: false),
      RegExp(r'<embed[^>]*>', caseSensitive: false),
      RegExp(r'<object[^>]*>', caseSensitive: false),
      RegExp(r'alert\(', caseSensitive: false),
      RegExp(r'prompt\(', caseSensitive: false),
      RegExp(r'confirm\(', caseSensitive: false),
      RegExp(r'eval\(', caseSensitive: false),
      RegExp(r'execScript', caseSensitive: false),
    ];
    return patterns.any((p) => p.hasMatch(input));
  }

  Future<void> saveSecurely(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sec_$key', encrypt(value));
  }

  Future<String?> readSecurely(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final encrypted = prefs.getString('sec_$key');
    if (encrypted == null) return null;
    return decrypt(encrypted);
  }

  Future<void> removeSecurely(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('sec_$key');
  }
}

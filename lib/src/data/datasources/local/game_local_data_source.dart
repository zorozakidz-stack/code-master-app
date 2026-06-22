import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class GameLocalDataSource {
  static const String _gameContentPath = 'assets/data/game_content.json';

  Map<String, dynamic>? _cachedData;

  Future<Map<String, dynamic>> _loadGameData() async {
    if (_cachedData != null) return _cachedData!;
    final String response = await rootBundle.loadString(_gameContentPath);
    _cachedData = await json.decode(response);
    return _cachedData!;
  }

  Future<List<Map<String, dynamic>>> getDuelQuestions(String language) async {
    try {
      final data = await _loadGameData();
      final List<dynamic> questions = data['duel'][language] ?? [];
      return questions.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Error loading duel questions for $language: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMissingPieceQuestions(String language) async {
    try {
      final data = await _loadGameData();
      final List<dynamic> questions = data['missing_piece'][language] ?? [];
      return questions.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Error loading missing piece questions for $language: $e');
      return [];
    }
  }
}

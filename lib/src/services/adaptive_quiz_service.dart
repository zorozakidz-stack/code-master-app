import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/quiz_question.dart';

class AdaptiveQuizService {
  static final AdaptiveQuizService instance = AdaptiveQuizService._internal();
  factory AdaptiveQuizService() => instance;
  AdaptiveQuizService._internal();

  List<QuizQuestion> _cachedQuestions = [];
  bool _loaded = false;

  Future<List<QuizQuestion>> getQuestions(String courseId) async {
    if (!_loaded) {
      await _loadQuestions();
    }
    return _cachedQuestions.where((q) => q.courseId == courseId).toList();
  }

  List<QuizQuestion> pickAdaptiveQuestions(List<QuizQuestion> all, {int count = 10}) {
    if (all.isEmpty) return [];

    final easy = all.where((q) => q.difficulty == 1).toList()..shuffle();
    final medium = all.where((q) => q.difficulty == 2).toList()..shuffle();
    final hard = all.where((q) => q.difficulty == 3).toList()..shuffle();

    final picked = <QuizQuestion>[];
    picked.addAll(easy.take((count / 3).ceil()));
    picked.addAll(medium.take((count / 3).ceil()));
    picked.addAll(hard.take(count - picked.length));

    picked.shuffle();
    return picked.take(count).toList();
  }

  Future<void> _loadQuestions() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/quizzes.json');
      final List<dynamic> list = jsonDecode(jsonString);
      _cachedQuestions = list.map((e) => QuizQuestion.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      _cachedQuestions = [];
    }
    _loaded = true;
  }

  Future<void> saveQuizResult(String courseId, int score, int total, bool passed) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'quiz_result_${courseId}_latest';
    await prefs.setString(key, jsonEncode({
      'score': score,
      'total': total,
      'passed': passed,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    }));
  }

  Future<Map<String, dynamic>?> getLatestResult(String courseId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('quiz_result_${courseId}_latest');
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clearResults(String courseId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('quiz_result_${courseId}_latest');
  }
}

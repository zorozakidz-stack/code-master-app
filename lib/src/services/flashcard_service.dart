import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/flashcard.dart';

class FlashcardService {
  static final FlashcardService instance = FlashcardService._internal();
  factory FlashcardService() => instance;
  FlashcardService._internal();

  List<Flashcard> _cachedFlashcards = [];
  bool _loaded = false;

  Future<List<Flashcard>> getFlashcards(String courseId) async {
    if (!_loaded) {
      await _loadFlashcards();
    }
    return _cachedFlashcards.where((f) => f.courseId == courseId).toList();
  }

  Future<List<Flashcard>> getAllFlashcards() async {
    if (!_loaded) {
      await _loadFlashcards();
    }
    return _cachedFlashcards;
  }

  Future<void> _loadFlashcards() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/flashcards.json');
      final List<dynamic> list = jsonDecode(jsonString);
      _cachedFlashcards = list.map((e) => Flashcard.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      _cachedFlashcards = [];
    }
    _loaded = true;
  }

  Future<Set<String>> getReviewedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('flashcard_reviewed') ?? '[]';
    return Set<String>.from(jsonDecode(raw));
  }

  Future<void> markReviewed(String flashcardId) async {
    final reviewed = await getReviewedIds();
    reviewed.add(flashcardId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('flashcard_reviewed', jsonEncode(reviewed.toList()));
  }

  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('flashcard_reviewed');
  }
}

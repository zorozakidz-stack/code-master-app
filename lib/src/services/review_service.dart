import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class ReviewSchedule {
  final String lessonId;
  final String lessonTitle;
  final String courseId;
  final int completedAt;
  final List<int> reviewDelays;
  final List<int> reviewedAt;
  int currentStep;

  ReviewSchedule({
    required this.lessonId,
    required this.lessonTitle,
    required this.courseId,
    required this.completedAt,
    List<int>? reviewDelays,
    List<int>? reviewedAt,
    this.currentStep = 0,
  })  : reviewDelays = reviewDelays ?? [1, 3, 7, 14],
        reviewedAt = reviewedAt ?? [];

  int get nextReviewAt {
    if (currentStep >= reviewDelays.length) return -1;
    return completedAt + reviewDelays[currentStep] * 86400000;
  }

  bool get isComplete => currentStep >= reviewDelays.length;
  bool get isDue => !isComplete && nextReviewAt <= DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() {
    return {
      'lesson_id': lessonId,
      'lesson_title': lessonTitle,
      'course_id': courseId,
      'completed_at': completedAt,
      'review_delays': reviewDelays,
      'reviewed_at': reviewedAt,
      'current_step': currentStep,
    };
  }

  factory ReviewSchedule.fromMap(Map<String, dynamic> map) {
    return ReviewSchedule(
      lessonId: map['lesson_id'] ?? '',
      lessonTitle: map['lesson_title'] ?? '',
      courseId: map['course_id'] ?? '',
      completedAt: map['completed_at'] ?? 0,
      reviewDelays: List<int>.from(map['review_delays'] ?? [1, 3, 7, 14]),
      reviewedAt: List<int>.from(map['reviewed_at'] ?? []),
      currentStep: map['current_step'] ?? 0,
    );
  }
}

class ReviewService {
  static final ReviewService instance = ReviewService._internal();
  factory ReviewService() => instance;
  ReviewService._internal();

  Future<List<ReviewSchedule>> getAllSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('review_schedules');
    if (raw == null) return [];
    final List<dynamic> list = jsonDecode(raw);
    return list.map((e) => ReviewSchedule.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> _saveSchedules(List<ReviewSchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('review_schedules', jsonEncode(schedules.map((s) => s.toMap()).toList()));
  }

  Future<void> scheduleReview(String lessonId) async {
    await scheduleReviews(lessonId, lessonId, '');
  }

  Future<int> getDueReviewCount() async {
    return getDueCount();
  }

  Future<void> scheduleReviews(String lessonId, String lessonTitle, String courseId) async {
    final schedules = await getAllSchedules();
    final existing = schedules.where((s) => s.lessonId == lessonId).toList();
    if (existing.isNotEmpty) return;

    schedules.add(ReviewSchedule(
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      courseId: courseId,
      completedAt: DateTime.now().millisecondsSinceEpoch,
    ));
    await _saveSchedules(schedules);
    _scheduleReviewNotification(lessonTitle);
  }

  void _scheduleReviewNotification(String lessonTitle) async {
    final dueCount = await getDueReviewCount();
    if (dueCount > 0) {
      NotificationService.instance.showInstantAlert(
        'مراجعة الدروس 📚',
        'لديك $dueCount مراجعة مستحقة. حفظ المعلومات يتطلب مراجعة منتظمة!',
      );
    }
  }

  Future<List<ReviewSchedule>> getDueReviews() async {
    final all = await getAllSchedules();
    return all.where((s) => s.isDue).toList();
  }

  Future<int> getDueCount() async {
    return (await getDueReviews()).length;
  }

  Future<void> markReviewComplete(String lessonId) async {
    final schedules = await getAllSchedules();
    final idx = schedules.indexWhere((s) => s.lessonId == lessonId);
    if (idx == -1) return;

    final schedule = schedules[idx];
    schedule.reviewedAt.add(DateTime.now().millisecondsSinceEpoch);
    schedule.currentStep++;
    schedules[idx] = schedule;
    await _saveSchedules(schedules);
  }

  Future<void> resetLesson(String lessonId) async {
    final schedules = await getAllSchedules();
    schedules.removeWhere((s) => s.lessonId == lessonId);
    await _saveSchedules(schedules);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('review_schedules');
  }
}

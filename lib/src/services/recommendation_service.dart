import '../config/dependencies.dart';
import '../data/repositories/course_repository.dart';
import '../data/repositories/lesson_repository.dart';

class RecommendedCourse {
  final String courseId;
  final String title;
  final String description;
  final String iconName;
  final String colorHex;
  final String reason;

  RecommendedCourse({
    required this.courseId,
    required this.title,
    required this.description,
    required this.iconName,
    required this.colorHex,
    required this.reason,
  });
}

class RecommendationService {
  RecommendationService._();
  static final RecommendationService instance = RecommendationService._();

  static const List<Map<String, String>> _chain = [
    {'courseId': 'c_python', 'title': 'Python', 'reason': 'ابدأ رحلتك مع Python! أفضل لغة للمبتدئين'},
    {'courseId': 'c_js', 'title': 'JavaScript', 'reason': 'أكمل JavaScript! الخطوة التالية بعد Python'},
    {'courseId': 'typescript_course', 'title': 'TypeScript', 'reason': 'طور مهاراتك مع TypeScript!'},
    {'courseId': 'rust_course', 'title': 'Rust', 'reason': 'تحدى نفسك مع Rust! لغة الأنظمة الآمنة'},
    {'courseId': 'go_course', 'title': 'Go', 'reason': 'أنت متقدم جداً! جرب Go كلغة جديدة'},
  ];

  Future<RecommendedCourse?> getRecommendation() async {
    try {
      final completedCounts = await sl<LessonRepository>().getCompletedLessonCountByCourse();
      final courses = await sl<CourseRepository>().getActiveCourses();

      bool isCourseCompleted(String courseId, int totalLessons) {
        final completed = (completedCounts[courseId] ?? 0);
        return completed >= totalLessons;
      }

      for (final step in _chain) {
        final courseId = step['courseId']!;
        final course = courses.where((c) => c.id == courseId).firstOrNull;
        if (course == null) continue;

        if (!isCourseCompleted(courseId, course.totalLessons)) {
          return RecommendedCourse(
            courseId: courseId,
            title: step['title']!,
            description: course.description,
            iconName: course.iconName,
            colorHex: course.colorHex,
            reason: step['reason']!,
          );
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}

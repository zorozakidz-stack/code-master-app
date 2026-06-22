import 'package:flutter/foundation.dart';
import '../datasources/local/curriculum_local_data_source.dart';
import '../models/course_model.dart';

class CourseRepository {
  final CurriculumLocalDataSource _curriculumDataSource = CurriculumLocalDataSource();
  final List<CourseModel> _mockCourses = [
      CourseModel(id: 'c_python', title: 'Python', description: 'لغة الذكاء الاصطناعي والأتمتة', iconName: 'python', colorHex: '#3776AB', totalLessons: 42, totalExercises: 20, difficulty: 'مبتدئ', durationWeeks: 8, imagePath: 'assets/images/python_course.png', createdAt: '', isActive: 1),
      CourseModel(id: 'c_js', title: 'JavaScript', description: 'لغة الويب التفاعلية والواجهات', iconName: 'javascript', colorHex: '#F7DF1E', totalLessons: 38, totalExercises: 15, difficulty: 'مبتدئ', durationWeeks: 7, imagePath: 'assets/images/javascript_course.png', createdAt: '', isActive: 1),
      CourseModel(id: 'c_java', title: 'Java', description: 'تطبيقات الأندرويد والأنظمة الضخمة', iconName: 'java', colorHex: '#007396', totalLessons: 55, totalExercises: 25, difficulty: 'متوسط', durationWeeks: 10, imagePath: 'assets/images/java_course.png', createdAt: '', isActive: 1),
      CourseModel(id: 'c_cpp', title: 'C++', description: 'لغة الأنظمة والألعاب عالية الأداء', iconName: 'cpp', colorHex: '#00599C', totalLessons: 60, totalExercises: 30, difficulty: 'متقدم', durationWeeks: 12, imagePath: 'assets/images/cpp_course.png', createdAt: '', isActive: 1),
      CourseModel(id: 'c_dart', title: 'Dart', description: 'تطوير تطبيقات الموبايل بـ Flutter', iconName: 'dart', colorHex: '#0175C2', totalLessons: 30, totalExercises: 12, difficulty: 'مبتدئ', durationWeeks: 6, imagePath: 'assets/images/dart_course.png', createdAt: '', isActive: 1),
      CourseModel(id: 'typescript_course', title: 'TypeScript', description: 'لغة البرمجة التي توسع JavaScript', iconName: 'javascript_line', colorHex: '#3178C6', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متوسط', durationWeeks: 8, imagePath: 'assets/images/courses/typescript.png', createdAt: '', isActive: 1),
      CourseModel(id: 'csharp_course', title: 'C#', description: 'لغة Microsoft لتطوير الألعاب والأنظمة', iconName: 'window_line', colorHex: '#68217A', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متقدم', durationWeeks: 8, imagePath: 'assets/images/courses/csharp.png', createdAt: '', isActive: 1),
      CourseModel(id: 'go_course', title: 'Go', description: 'لغة Google للخوادم والأنظمة السحابية', iconName: 'terminal_window_line', colorHex: '#00ADD8', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متوسط', durationWeeks: 7, imagePath: 'assets/images/courses/go.png', createdAt: '', isActive: 1),
      CourseModel(id: 'rust_course', title: 'Rust', description: 'لغة الأنظمة الأسرع والأكثر أماناً', iconName: 'terminal_box_line', colorHex: '#DEA584', totalLessons: 60, totalExercises: 180, difficulty: 'متوسط إلى متقدم', durationWeeks: 10, imagePath: 'assets/images/courses/rust.png', createdAt: '', isActive: 1),
      CourseModel(id: 'kotlin_course', title: 'Kotlin', description: 'لغة أندرويد الرسمية. حديثة وآمنة', iconName: 'android_line', colorHex: '#7F52FF', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متوسط', durationWeeks: 7, imagePath: 'assets/images/courses/kotlin.png', createdAt: '', isActive: 1),
      CourseModel(id: 'swift_course', title: 'Swift', description: 'لغة Apple لتطوير iOS و macOS', iconName: 'apple_line', colorHex: '#F05138', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متوسط', durationWeeks: 7, imagePath: 'assets/images/courses/swift.png', createdAt: '', isActive: 1),
      CourseModel(id: 'ruby_course', title: 'Ruby', description: 'لغة برمجة ديناميكية أنيقة', iconName: 'gem_line', colorHex: '#CC342D', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متوسط', durationWeeks: 7, imagePath: 'assets/images/courses/ruby.png', createdAt: '', isActive: 1),
      CourseModel(id: 'php_course', title: 'PHP', description: 'لغة الويب الأكثر انتشاراً', iconName: 'php_line', colorHex: '#777BB4', totalLessons: 60, totalExercises: 180, difficulty: 'مبتدئ إلى متوسط', durationWeeks: 8, imagePath: 'assets/images/courses/php.png', createdAt: '', isActive: 1),
    ];

  Future<List<CourseModel>> getAllCourses() async {
    try {
      final courses = await _curriculumDataSource.getCourses();
      if (courses.isNotEmpty) return courses;
    } catch (e) {
      if (kDebugMode) print('Error loading courses from JSON: $e');
    }
    return _mockCourses;
  }

  Future<CourseModel?> getCourseById(String id) async {
    try {
      final courses = await _curriculumDataSource.getCourses();
      final course = courses.where((c) => c.id == id).firstOrNull;
      if (course != null) return course;
    } catch (e) {
      if (kDebugMode) print('Error loading course from JSON: $e');
    }

    try {
      return _mockCourses.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<CourseModel>> getActiveCourses() async {
    try {
      final courses = await _curriculumDataSource.getCourses();
      if (courses.isNotEmpty) {
        return courses.where((c) => c.isActive == 1).toList();
      }
    } catch (e) {
      if (kDebugMode) print('Error loading active courses from JSON: $e');
    }
    return _mockCourses;
  }
}

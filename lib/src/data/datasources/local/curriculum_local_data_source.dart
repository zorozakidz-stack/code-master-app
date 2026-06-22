import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../models/exercise_model.dart';
import '../../models/quiz_model.dart';
import '../../../services/course_download_service.dart';

class CurriculumLocalDataSource {
  static const String _coursesPath = 'assets/data/courses.json';

  final Map<String, String> _jsonCache = {};

  Future<String> _loadJson(String path) async {
    if (_jsonCache.containsKey(path)) return _jsonCache[path]!;
    String response = await rootBundle.loadString(path);
    if (response.isNotEmpty && response.codeUnitAt(0) == 0xFEFF) {
      response = response.substring(1);
    }
    _jsonCache[path] = response;
    return response;
  }

  Future<List<CourseModel>> getCourses() async {
    try {
      final String response = await _loadJson(_coursesPath);
      final List<dynamic> jsonList = await json.decode(response);
      return jsonList.map((json) => CourseModel.fromMap(json)).toList();
    } catch (e) {
      debugPrint('Error loading courses from JSON: $e');
      return [];
    }
  }

  String _getCoursePath(String courseId) {
    return 'assets/data/curriculum/$courseId.json';
  }

  Future<List<LessonModel>> getLessonsByCourseFromLessonId(String lessonId) async {
    final courseId = _getCourseIdFromLessonId(lessonId);
    if (courseId.isEmpty) return [];
    return getLessonsByCourse(courseId);
  }

  Future<List<LessonModel>> getLessonsByCourse(String courseId) async {
    final remoteData = await _loadCourseData(courseId);
    if (remoteData != null) {
      final List<dynamic> lessonsJson = remoteData['lessons'] ?? [];
      return _parseLessons(lessonsJson, courseId);
    }
    try {
      final String response = await _loadJson(_getCoursePath(courseId));
      final data = await json.decode(response);
      final List<dynamic> lessonsJson = data['lessons'] ?? [];
      return _parseLessons(lessonsJson, courseId);
    } catch (e) {
      debugPrint('Error loading lessons for $courseId: $e');
      return [];
    }
  }

  List<LessonModel> _parseLessons(List<dynamic> lessonsJson, String courseId) {
    return lessonsJson.map((json) {
      final data = Map<String, dynamic>.from(json);
      data['course_id'] = courseId;
      if (data['sections'] != null && (data['content'] == null || (data['content'] as String).isEmpty)) {
        final sections = data['sections'] as List;
        final contents = sections.map((s) => (s as Map)['content'] ?? '').where((c) => (c as String).isNotEmpty);
        data['content'] = contents.join('\n\n');
        final codeExamples = sections
            .map((s) => s['live_code']?['code'] ?? s['live_code']?['initial_code'] ?? '')
            .where((c) => (c as String).isNotEmpty);
        data['code_example'] = codeExamples.join('\n\n');
      }
      return LessonModel.fromMap(data);
    }).toList();
  }

  String _simpleCourseId(String courseId) {
    const suffix = '_course';
    return courseId.endsWith(suffix)
        ? courseId.substring(0, courseId.length - suffix.length)
        : courseId;
  }

  Future<Map<String, dynamic>?> _loadCourseData(String courseId) async {
    final downloadService = CourseDownloadService.instance;
    final simpleId = _simpleCourseId(courseId);
    final local = await downloadService.getCourseFromLocal(simpleId);
    if (local != null) return local;
    final online = await downloadService.downloadCourse(simpleId);
    if (online != null) {
      await downloadService.saveCourseToLocal(simpleId, online);
      return online;
    }
    return null;
  }

  Future<String> _loadCourseDataJson(String courseId) async {
    final remoteData = await _loadCourseData(courseId);
    if (remoteData != null) return json.encode(remoteData);
    return _loadJson(_getCoursePath(courseId));
  }

  Future<List<ExerciseModel>> getExercisesByLesson(String lessonId) async {
    String courseId = _getCourseIdFromLessonId(lessonId);
    if (courseId.isEmpty) return [];

    try {
      final String response = await _loadCourseDataJson(courseId);
      final data = await json.decode(response);
      final List<dynamic> lessonsJson = data['lessons'] ?? [];

      final lessonJson = lessonsJson.firstWhere(
        (l) => l['id'] == lessonId,
        orElse: () => null,
      );

      if (lessonJson != null && lessonJson['exercises'] != null) {
        final List<dynamic> exercisesJson = lessonJson['exercises'];
        return exercisesJson.asMap().entries.map((entry) {
          final json = entry.value;
          final index = entry.key;
          final normalized = {
            'id': json['id'] ?? '${lessonId}_ex_${index + 1}',
            'lesson_id': lessonId,
            'title': json['title'] ?? json['instructions'] ?? 'تمرين ${index + 1}',
            'description': json['description'] ?? json['instructions'] ?? '',
            'initial_code': json['initial_code'] ?? '',
            'expected_output': json['expected_output'] ?? '',
            'hint': json['hint'] ?? json['solution_hint'] ?? '',
            'xp_reward': json['xp_reward'] ?? 10,
            'difficulty': json['difficulty'] ?? 'مبتدئ',
            'order_number': json['order_number'] ?? (index + 1),
            'is_solved': json['is_solved'] is bool ? (json['is_solved'] ? 1 : 0) : (json['is_solved'] ?? 0),
          };
          return ExerciseModel.fromMap(normalized);
        }).toList();
      }
    } catch (e) {
      debugPrint('Error loading exercises for $lessonId: $e');
    }
    return [];
  }

  Future<List<QuizModel>> getQuizzesByLesson(String lessonId) async {
    String courseId = _getCourseIdFromLessonId(lessonId);
    if (courseId.isEmpty) return [];

    try {
      final String response = await _loadCourseDataJson(courseId);
      final data = await json.decode(response);
      final List<dynamic> lessonsJson = data['lessons'] ?? [];

      final lessonJson = lessonsJson.firstWhere(
        (l) => l['id'] == lessonId,
        orElse: () => null,
      );

      if (lessonJson != null) {
        final dynamic quizData = lessonJson['quizzes'] ?? lessonJson['quiz'];
        if (quizData != null) {
          final List<dynamic> quizzesList = quizData is List ? quizData : [quizData];
          return quizzesList.map((json) {
            final normalized = {
              'id': json['id'] ?? '${lessonId}_quiz',
              'lesson_id': lessonId,
              'question': json['question'] ?? '',
              'option_a': json['option_a'] ?? (json['options'] != null && json['options'].length > 0 ? json['options'][0] : ''),
              'option_b': json['option_b'] ?? (json['options'] != null && json['options'].length > 1 ? json['options'][1] : ''),
              'option_c': json['option_c'] ?? (json['options'] != null && json['options'].length > 2 ? json['options'][2] : ''),
              'option_d': json['option_d'] ?? (json['options'] != null && json['options'].length > 3 ? json['options'][3] : ''),
              'correct_option': json['correct_option'] ?? (json['correct'] != null ? 'ABCD'[json['correct'] as int] : ''),
              'explanation': json['explanation'] ?? '',
              'order_number': json['order_number'] ?? 0,
            };
            return QuizModel.fromMap(normalized);
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('Error loading quizzes for $lessonId: $e');
    }
    return [];
  }

  String getCourseIdForLesson(String lessonId) {
    return _getCourseIdFromLessonId(lessonId);
  }

  String _getCourseIdFromLessonId(String lessonId) {
    if (lessonId.startsWith('l_py_') || lessonId.startsWith('py_') || lessonId.startsWith('py-')) return 'python_course';
    if (lessonId.startsWith('l_js_') || lessonId.startsWith('js-')) return 'javascript_course';
    if (lessonId.startsWith('typescript-') || lessonId.startsWith('ts-')) return 'typescript_course';
    if (lessonId.startsWith('rust-')) return 'rust_course';
    if (lessonId.startsWith('go-')) return 'go_course';
    if (lessonId.startsWith('l_java_') || lessonId.startsWith('java-')) return 'java_course';
    if (lessonId.startsWith('l_cpp_') || lessonId.startsWith('cpp-')) return 'cpp_course';
    if (lessonId.startsWith('l_dart_') || lessonId.startsWith('dart-')) return 'dart_course';
    if (lessonId.startsWith('advanced_sql-')) return 'advanced_sql_course';
    if (lessonId.startsWith('l_sql_') || lessonId.startsWith('sql-')) return 'sql_course';
    if (lessonId.startsWith('l_html_') || lessonId.startsWith('html-') || lessonId.startsWith('css-')) return 'html_css_course';
    if (lessonId.startsWith('swift-')) return 'swift_course';
    if (lessonId.startsWith('kotlin-')) return 'kotlin_course';
    if (lessonId.startsWith('ruby-')) return 'ruby_course';
    if (lessonId.startsWith('php-')) return 'php_course';
    if (lessonId.startsWith('csharp-')) return 'csharp_course';
    if (lessonId.startsWith('l_cyber_') || lessonId.startsWith('cyber-')) return 'cybersecurity_course';
    if (lessonId.startsWith('l_kali_') || lessonId.startsWith('kali-')) return 'kali_linux_course';
    if (lessonId.startsWith('l_net_') || lessonId.startsWith('net-') || lessonId.startsWith('network-')) return 'networking_course';
    if (lessonId.startsWith('l_auto_') || lessonId.startsWith('auto-')) return 'automation_course';
    if (lessonId.startsWith('l_cloud_') || lessonId.startsWith('cloud-')) return 'cloud_course';
    if (lessonId.startsWith('l_block_') || lessonId.startsWith('block-')) return 'blockchain_course';
    if (lessonId.startsWith('l_iot_') || lessonId.startsWith('iot-')) return 'iot_course';
    if (lessonId.startsWith('l_rob_') || lessonId.startsWith('rob-')) return 'robotics_course';
    if (lessonId.startsWith('react_native-')) return 'react_native_course';
    if (lessonId.startsWith('react-')) return 'react_course';
    if (lessonId.startsWith('vue-')) return 'vue_course';
    if (lessonId.startsWith('angular-')) return 'angular_course';
    if (lessonId.startsWith('nodejs-')) return 'nodejs_course';
    if (lessonId.startsWith('flutter_advanced-')) return 'flutter_advanced_course';
    if (lessonId.startsWith('docker_k8s-')) return 'docker_k8s_course';
    if (lessonId.startsWith('docker-')) return 'docker_course';
    if (lessonId.startsWith('kubernetes-')) return 'kubernetes_course';
    if (lessonId.startsWith('aws-')) return 'aws_course';
    if (lessonId.startsWith('azure-')) return 'azure_course';
    if (lessonId.startsWith('gcp-')) return 'gcp_course';
    if (lessonId.startsWith('devops-')) return 'devops_course';
    if (lessonId.startsWith('git_advanced-')) return 'git_advanced_course';
    if (lessonId.startsWith('git-')) return 'git_course';
    if (lessonId.startsWith('mobile_development-')) return 'mobile_development_course';
    if (lessonId.startsWith('data_science-')) return 'data_science_course';
    if (lessonId.startsWith('machine_learning-')) return 'machine_learning_course';
    if (lessonId.startsWith('deep_learning-')) return 'deep_learning_course';
    if (lessonId.startsWith('ai-')) return 'ai_course';
    if (lessonId.startsWith('linux_admin-')) return 'linux_admin_course';
    if (lessonId.startsWith('system_design-')) return 'system_design_course';
    if (lessonId.startsWith('microservices-')) return 'microservices_course';
    if (lessonId.startsWith('api_development-')) return 'api_development_course';
    if (lessonId.startsWith('software_testing-')) return 'software_testing_course';
    if (lessonId.startsWith('database_admin-')) return 'database_admin_course';
    if (lessonId.startsWith('agile-')) return 'agile_course';
    if (lessonId.startsWith('data_visualization-')) return 'data_visualization_course';
    if (lessonId.startsWith('cicd-')) return 'cicd_course';
    if (lessonId.startsWith('terraform-')) return 'terraform_course';
    if (lessonId.startsWith('blender-')) return 'blender_course';
    if (lessonId.startsWith('davinci-')) return 'davinci_course';
    if (lessonId.startsWith('powerbi-')) return 'powerbi_course';
    if (lessonId.startsWith('figma_ui_ux-')) return 'figma_ui_ux_course';
    if (lessonId.startsWith('electron-')) return 'electron_course';
    if (lessonId.startsWith('vite_webpack-')) return 'vite_webpack_course';
    if (lessonId.startsWith('unity-')) return 'unity_course';
    if (lessonId.startsWith('godot-')) return 'godot_course';
    if (lessonId.startsWith('unreal-')) return 'unreal_course';
    if (lessonId.startsWith('malware_analysis-')) return 'malware_analysis_course';
    if (lessonId.startsWith('home_network_security-')) return 'home_network_security_course';
    if (lessonId.startsWith('digital_forensics-')) return 'digital_forensics_course';
    if (lessonId.startsWith('web_pentest-')) return 'web_pentest_course';
    if (lessonId.startsWith('r-')) return 'r_course';
    if (lessonId.startsWith('matlab-')) return 'matlab_course';
    return '';
  }
}

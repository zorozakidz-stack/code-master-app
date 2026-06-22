import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../data/models/project.dart';

class ProjectService {
  static final ProjectService instance = ProjectService._internal();
  factory ProjectService() => instance;
  ProjectService._internal();

  List<Project> _cachedProjects = [];
  bool _loaded = false;

  Future<List<Project>> getProjects(String courseId) async {
    if (!_loaded) {
      await _loadProjects();
    }
    return _cachedProjects.where((p) => p.courseId == courseId).toList();
  }

  Future<Project?> getProjectById(String id) async {
    if (!_loaded) {
      await _loadProjects();
    }
    try {
      return _cachedProjects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadProjects() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/projects.json');
      final List<dynamic> list = jsonDecode(jsonString);
      _cachedProjects = list.map((e) => Project.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      _cachedProjects = [];
    }
    _loaded = true;
  }
}

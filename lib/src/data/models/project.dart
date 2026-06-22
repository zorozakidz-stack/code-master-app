class Project {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final List<String> steps;
  final String expectedOutput;
  final String solutionCode;
  final int difficulty;
  final int estimatedMinutes;

  const Project({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.steps,
    required this.expectedOutput,
    required this.solutionCode,
    this.difficulty = 1,
    this.estimatedMinutes = 30,
  });

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] ?? '',
      courseId: map['course_id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      steps: List<String>.from(map['steps'] ?? []),
      expectedOutput: map['expected_output'] ?? '',
      solutionCode: map['solution_code'] ?? '',
      difficulty: map['difficulty'] ?? 1,
      estimatedMinutes: map['estimated_minutes'] ?? 30,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'steps': steps,
      'expected_output': expectedOutput,
      'solution_code': solutionCode,
      'difficulty': difficulty,
      'estimated_minutes': estimatedMinutes,
    };
  }
}

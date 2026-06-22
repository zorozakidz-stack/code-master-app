class ExerciseModel {
  final String id;
  final String lessonId;
  final String title;
  final String description;
  final String initialCode;
  final String expectedOutput;
  final String hint;
  final int xpReward;
  final String difficulty;
  final int orderNumber;
  final int isSolved;

  ExerciseModel({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.description,
    required this.initialCode,
    required this.expectedOutput,
    required this.hint,
    required this.xpReward,
    required this.difficulty,
    required this.orderNumber,
    required this.isSolved,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] ?? '',
      lessonId: map['lesson_id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      initialCode: map['initial_code'] ?? '',
      expectedOutput: map['expected_output'] ?? '',
      hint: map['hint'] ?? '',
      xpReward: map['xp_reward'] ?? 0,
      difficulty: map['difficulty'] ?? '',
      orderNumber: map['order_number'] ?? 0,
      isSolved: map['is_solved'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'title': title,
      'description': description,
      'initial_code': initialCode,
      'expected_output': expectedOutput,
      'hint': hint,
      'xp_reward': xpReward,
      'difficulty': difficulty,
      'order_number': orderNumber,
      'is_solved': isSolved,
    };
  }

  ExerciseModel copyWith({
    String? id,
    String? lessonId,
    String? title,
    String? description,
    String? initialCode,
    String? expectedOutput,
    String? hint,
    int? xpReward,
    String? difficulty,
    int? orderNumber,
    int? isSolved,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      title: title ?? this.title,
      description: description ?? this.description,
      initialCode: initialCode ?? this.initialCode,
      expectedOutput: expectedOutput ?? this.expectedOutput,
      hint: hint ?? this.hint,
      xpReward: xpReward ?? this.xpReward,
      difficulty: difficulty ?? this.difficulty,
      orderNumber: orderNumber ?? this.orderNumber,
      isSolved: isSolved ?? this.isSolved,
    );
  }

  @override
  String toString() => 'ExerciseModel(title: $title, difficulty: $difficulty)';
}

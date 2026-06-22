class QuizQuestion {
  final String id;
  final String courseId;
  final String question;
  final List<String> options;
  final int correctIndex;
  final int difficulty;

  const QuizQuestion({
    required this.id,
    required this.courseId,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.difficulty,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      id: map['id'] ?? '',
      courseId: map['course_id'] ?? '',
      question: map['question'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correct_index'] ?? 0,
      difficulty: map['difficulty'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'question': question,
      'options': options,
      'correct_index': correctIndex,
      'difficulty': difficulty,
    };
  }
}

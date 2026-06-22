class PhaseQuizModel {
  final String id;
  final String courseId;
  final int phaseNumber;
  final int lessonStart;
  final int lessonEnd;
  final String title;
  final String description;
  final double requiredScore;
  final int xpReward;
  final bool isCompleted;
  final double bestScore;
  final int attempts;

  PhaseQuizModel({
    required this.id,
    required this.courseId,
    required this.phaseNumber,
    required this.lessonStart,
    required this.lessonEnd,
    required this.title,
    required this.description,
    this.requiredScore = 70.0,
    this.xpReward = 100,
    this.isCompleted = false,
    this.bestScore = 0.0,
    this.attempts = 0,
  });

  factory PhaseQuizModel.fromMap(Map<String, dynamic> map) {
    return PhaseQuizModel(
      id: map['id'] ?? '',
      courseId: map['course_id'] ?? '',
      phaseNumber: map['phase_number'] ?? 0,
      lessonStart: map['lesson_start'] ?? 0,
      lessonEnd: map['lesson_end'] ?? 0,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      requiredScore: (map['required_score'] ?? 70.0).toDouble(),
      xpReward: map['xp_reward'] ?? 100,
      isCompleted: (map['is_completed'] ?? 0) == 1,
      bestScore: (map['best_score'] ?? 0.0).toDouble(),
      attempts: map['attempts'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'phase_number': phaseNumber,
      'lesson_start': lessonStart,
      'lesson_end': lessonEnd,
      'title': title,
      'description': description,
      'required_score': requiredScore,
      'xp_reward': xpReward,
      'is_completed': isCompleted ? 1 : 0,
      'best_score': bestScore,
      'attempts': attempts,
    };
  }

  PhaseQuizModel copyWith({
    String? id,
    String? courseId,
    int? phaseNumber,
    int? lessonStart,
    int? lessonEnd,
    String? title,
    String? description,
    double? requiredScore,
    int? xpReward,
    bool? isCompleted,
    double? bestScore,
    int? attempts,
  }) {
    return PhaseQuizModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      phaseNumber: phaseNumber ?? this.phaseNumber,
      lessonStart: lessonStart ?? this.lessonStart,
      lessonEnd: lessonEnd ?? this.lessonEnd,
      title: title ?? this.title,
      description: description ?? this.description,
      requiredScore: requiredScore ?? this.requiredScore,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
      bestScore: bestScore ?? this.bestScore,
      attempts: attempts ?? this.attempts,
    );
  }
}

class PhaseQuizQuestionModel {
  final String id;
  final String quizId;
  final String question;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption; // 'A', 'B', 'C', 'D'
  final String explanation;
  final int orderNumber;

  PhaseQuizQuestionModel({
    required this.id,
    required this.quizId,
    required this.question,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    required this.explanation,
    required this.orderNumber,
  });

  factory PhaseQuizQuestionModel.fromMap(Map<String, dynamic> map) {
    return PhaseQuizQuestionModel(
      id: map['id'] ?? '',
      quizId: map['quiz_id'] ?? '',
      question: map['question'] ?? '',
      optionA: map['option_a'] ?? '',
      optionB: map['option_b'] ?? '',
      optionC: map['option_c'] ?? '',
      optionD: map['option_d'] ?? '',
      correctOption: map['correct_option'] ?? '',
      explanation: map['explanation'] ?? '',
      orderNumber: map['order_number'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'quiz_id': quizId,
      'question': question,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'correct_option': correctOption,
      'explanation': explanation,
      'order_number': orderNumber,
    };
  }

  PhaseQuizQuestionModel copyWith({
    String? id,
    String? quizId,
    String? question,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    String? correctOption,
    String? explanation,
    int? orderNumber,
  }) {
    return PhaseQuizQuestionModel(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      question: question ?? this.question,
      optionA: optionA ?? this.optionA,
      optionB: optionB ?? this.optionB,
      optionC: optionC ?? this.optionC,
      optionD: optionD ?? this.optionD,
      correctOption: correctOption ?? this.correctOption,
      explanation: explanation ?? this.explanation,
      orderNumber: orderNumber ?? this.orderNumber,
    );
  }
}

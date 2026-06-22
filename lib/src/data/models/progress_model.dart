class ProgressModel {
  final String id;
  final String userId;
  final String language;
  final int lessonsCompleted;
  final int totalLessons;
  final int exercisesSolved;
  final double progressPercent;
  final String lastLessonTitle;
  final String updatedAt;

  ProgressModel({
    required this.id,
    required this.userId,
    required this.language,
    required this.lessonsCompleted,
    required this.totalLessons,
    required this.exercisesSolved,
    required this.progressPercent,
    required this.lastLessonTitle,
    required this.updatedAt,
  });

  factory ProgressModel.fromMap(Map<String, dynamic> map) {
    return ProgressModel(
      id: map['id'],
      userId: map['user_id'],
      language: map['language'],
      lessonsCompleted: map['lessons_completed'],
      totalLessons: map['total_lessons'],
      exercisesSolved: map['exercises_solved'],
      progressPercent: (map['progress_percent'] as num).toDouble(),
      lastLessonTitle: map['last_lesson_title'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'language': language,
      'lessons_completed': lessonsCompleted,
      'total_lessons': totalLessons,
      'exercises_solved': exercisesSolved,
      'progress_percent': progressPercent,
      'last_lesson_title': lastLessonTitle,
      'updated_at': updatedAt,
    };
  }

  ProgressModel copyWith({
    String? id,
    String? userId,
    String? language,
    int? lessonsCompleted,
    int? totalLessons,
    int? exercisesSolved,
    double? progressPercent,
    String? lastLessonTitle,
    String? updatedAt,
  }) {
    return ProgressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      language: language ?? this.language,
      lessonsCompleted: lessonsCompleted ?? this.lessonsCompleted,
      totalLessons: totalLessons ?? this.totalLessons,
      exercisesSolved: exercisesSolved ?? this.exercisesSolved,
      progressPercent: progressPercent ?? this.progressPercent,
      lastLessonTitle: lastLessonTitle ?? this.lastLessonTitle,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'ProgressModel(language: $language, progress: $progressPercent%)';
}

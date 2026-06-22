class Flashcard {
  final String id;
  final String courseId;
  final String lessonId;
  final String term;
  final String definition;

  const Flashcard({
    required this.id,
    required this.courseId,
    required this.lessonId,
    required this.term,
    required this.definition,
  });

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] ?? '',
      courseId: map['course_id'] ?? '',
      lessonId: map['lesson_id'] ?? '',
      term: map['term'] ?? '',
      definition: map['definition'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'lesson_id': lessonId,
      'term': term,
      'definition': definition,
    };
  }
}

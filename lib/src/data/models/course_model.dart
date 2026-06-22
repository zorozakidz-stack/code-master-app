class CourseModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final String colorHex;
  final int totalLessons;
  final int totalExercises;
  final String difficulty;
  final int durationWeeks;
  final String imagePath;
  final int isActive;
  final String createdAt;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.colorHex,
    required this.totalLessons,
    required this.totalExercises,
    required this.difficulty,
    required this.durationWeeks,
    required this.imagePath,
    required this.isActive,
    required this.createdAt,
  });

  factory CourseModel.fromMap(Map<String, dynamic> map) {
    return CourseModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      iconName: map['icon_name'] ?? '',
      colorHex: map['color_hex'] ?? '#000000',
      totalLessons: map['total_lessons'] ?? 0,
      totalExercises: map['total_exercises'] ?? 0,
      difficulty: map['difficulty'] ?? '',
      durationWeeks: map['duration_weeks'] ?? 0,
      imagePath: map['image_path'] ?? '',
      isActive: map['is_active'] ?? 0,
      createdAt: map['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon_name': iconName,
      'color_hex': colorHex,
      'total_lessons': totalLessons,
      'total_exercises': totalExercises,
      'difficulty': difficulty,
      'duration_weeks': durationWeeks,
      'image_path': imagePath,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }

  CourseModel copyWith({
    String? id,
    String? title,
    String? description,
    String? iconName,
    String? colorHex,
    int? totalLessons,
    int? totalExercises,
    String? difficulty,
    int? durationWeeks,
    String? imagePath,
    int? isActive,
    String? createdAt,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      totalLessons: totalLessons ?? this.totalLessons,
      totalExercises: totalExercises ?? this.totalExercises,
      difficulty: difficulty ?? this.difficulty,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      imagePath: imagePath ?? this.imagePath,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'CourseModel(title: $title, lessons: $totalLessons)';
}

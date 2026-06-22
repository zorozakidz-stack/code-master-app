class LessonModel {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String content;
  final String codeExample;
  final int orderNumber;
  final int durationMinutes;
  final int xpReward;
  final int isCompleted;
  final int isNew;
  final String createdAt;
  final String? lastAccessedAt;
  final String? imagePath;
  final String? videoUrl;

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.content,
    required this.codeExample,
    required this.orderNumber,
    required this.durationMinutes,
    required this.xpReward,
    required this.isCompleted,
    required this.isNew,
    required this.createdAt,
    this.lastAccessedAt,
    this.imagePath,
    this.videoUrl,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    return LessonModel(
      id: map['id'] ?? '',
      courseId: map['course_id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      content: map['content'] ?? '',
      codeExample: map['code_example'] ?? '',
      orderNumber: map['order_number'] ?? 0,
      durationMinutes: map['duration_minutes'] ?? 0,
      xpReward: map['xp_reward'] ?? 0,
      isCompleted: map['is_completed'] is bool ? (map['is_completed'] ? 1 : 0) : (map['is_completed'] ?? 0),
      isNew: map['is_new'] is bool ? (map['is_new'] ? 1 : 0) : (map['is_new'] ?? 0),
      createdAt: map['created_at'] ?? '',
      lastAccessedAt: map['last_accessed_at'],
      imagePath: map['image_path'],
      videoUrl: map['video_url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'content': content,
      'code_example': codeExample,
      'order_number': orderNumber,
      'duration_minutes': durationMinutes,
      'xp_reward': xpReward,
      'is_completed': isCompleted,
      'is_new': isNew,
      'created_at': createdAt,
      'last_accessed_at': lastAccessedAt,
      'image_path': imagePath,
      'video_url': videoUrl,
    };
  }

  LessonModel copyWith({
    String? id,
    String? courseId,
    String? title,
    String? description,
    String? content,
    String? codeExample,
    int? orderNumber,
    int? durationMinutes,
    int? xpReward,
    int? isCompleted,
    int? isNew,
    String? createdAt,
    String? lastAccessedAt,
    String? imagePath,
    String? videoUrl,
  }) {
    return LessonModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      codeExample: codeExample ?? this.codeExample,
      orderNumber: orderNumber ?? this.orderNumber,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
      isNew: isNew ?? this.isNew,
      createdAt: createdAt ?? this.createdAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      imagePath: imagePath ?? this.imagePath,
      videoUrl: videoUrl ?? this.videoUrl,
    );
  }

  @override
  String toString() => 'LessonModel(title: $title, order: $orderNumber)';
}

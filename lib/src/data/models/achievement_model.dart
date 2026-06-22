class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final String colorHex;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final double progress;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.colorHex,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progress = 0.0,
  });

  factory AchievementModel.fromMap(Map<String, dynamic> map) {
    return AchievementModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      iconName: map['icon_name'] ?? '',
      colorHex: map['color_hex'] ?? '#FFD700',
      isUnlocked: (map['is_unlocked'] ?? 0) == 1,
      unlockedAt: map['unlocked_at'] != null ? DateTime.parse(map['unlocked_at']) : null,
      progress: (map['progress'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon_name': iconName,
      'color_hex': colorHex,
      'is_unlocked': isUnlocked ? 1 : 0,
      'unlocked_at': unlockedAt?.toIso8601String(),
      'progress': progress,
    };
  }

  AchievementModel copyWith({
    String? id,
    String? title,
    String? description,
    String? iconName,
    String? colorHex,
    bool? isUnlocked,
    DateTime? unlockedAt,
    double? progress,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
    );
  }
}

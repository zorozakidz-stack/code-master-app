class UserModel {
  final String id;
  final String name;
  final String username;
  final String email;
  final int level;
  final int xp;
  final int coins;
  final int streak;
  final String lastActiveDate;
  final String avatarSelected;
  final String themeSelected;
  final String createdAt;
  final bool isPremium;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.level,
    required this.xp,
    required this.coins,
    required this.streak,
    required this.lastActiveDate,
    required this.avatarSelected,
    required this.themeSelected,
    required this.createdAt,
    this.isPremium = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      username: map['username'],
      email: map['email'],
      level: map['level'],
      xp: map['xp'],
      coins: map['coins'],
      streak: map['streak'],
      lastActiveDate: map['last_active_date'],
      avatarSelected: map['avatar_selected'],
      themeSelected: map['theme_selected'],
      createdAt: map['created_at'],
      isPremium: map['is_premium'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'level': level,
      'xp': xp,
      'coins': coins,
      'streak': streak,
      'last_active_date': lastActiveDate,
      'avatar_selected': avatarSelected,
      'theme_selected': themeSelected,
      'created_at': createdAt,
      'is_premium': isPremium ? 1 : 0,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    int? level,
    int? xp,
    int? coins,
    int? streak,
    String? lastActiveDate,
    String? avatarSelected,
    String? themeSelected,
    String? createdAt,
    bool? isPremium,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      coins: coins ?? this.coins,
      streak: streak ?? this.streak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      avatarSelected: avatarSelected ?? this.avatarSelected,
      themeSelected: themeSelected ?? this.themeSelected,
      createdAt: createdAt ?? this.createdAt,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, username: $username, level: $level, xp: $xp, coins: $coins, streak: $streak)';
  }
}

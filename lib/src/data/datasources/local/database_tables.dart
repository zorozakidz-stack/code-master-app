class DatabaseTables {
  static Future<void> createTables(db) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const intDefault0 = 'INTEGER NOT NULL DEFAULT 0';
    const intDefault1 = 'INTEGER NOT NULL DEFAULT 1';

    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id $idType,
        name $textType,
        username $textType,
        email $textType,
        level $intDefault1,
        xp $intDefault0,
        coins $intDefault0,
        streak $intDefault0,
        last_active_date $textType,
        avatar_selected $textType,
        theme_selected $textType,
        created_at $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS progress (
        id $idType,
        user_id $textType,
        course_id $textType,
        lessons_completed $intDefault0,
        exercises_solved $intDefault0,
        updated_at $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS achievements (
        id $idType,
        user_id $textType,
        title $textType,
        description $textType,
        icon_name $textType,
        color_hex $textType,
        is_unlocked $intDefault0,
        unlocked_at $textType,
        progress REAL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS shop_items (
        id $idType,
        item_name $textType,
        item_type $textType,
        price $integerType,
        is_owned $intDefault0,
        is_active $intDefault0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS follow_requests (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        user_name TEXT,
        platform TEXT,
        platform_username TEXT,
        reward_coins INTEGER,
        status TEXT DEFAULT 'pending',
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS job_applications (
        id TEXT PRIMARY KEY,
        job_id TEXT,
        applicant_name TEXT,
        applicant_email TEXT,
        applicant_message TEXT,
        status TEXT DEFAULT 'pending',
        created_at TEXT,
        FOREIGN KEY (job_id) REFERENCES jobs(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmarks (
        id TEXT PRIMARY KEY,
        lesson_id TEXT NOT NULL,
        lesson_title TEXT NOT NULL,
        course_id TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS lesson_notes (
        id TEXT PRIMARY KEY,
        lesson_id TEXT NOT NULL UNIQUE,
        note_text TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS downloads (
        id TEXT PRIMARY KEY,
        lesson_id TEXT NOT NULL UNIQUE,
        lesson_title TEXT NOT NULL,
        course_id TEXT NOT NULL,
        content TEXT NOT NULL DEFAULT '',
        downloaded_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS reviews (
        id TEXT PRIMARY KEY,
        lesson_id TEXT NOT NULL,
        interval_index INTEGER NOT NULL DEFAULT 0,
        review_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS certificates (
        id TEXT PRIMARY KEY,
        course_id TEXT NOT NULL,
        course_name TEXT NOT NULL,
        score INTEGER NOT NULL,
        total INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS game_progress (
        id TEXT PRIMARY KEY,
        game_type TEXT NOT NULL,
        level INTEGER NOT NULL DEFAULT 1,
        score INTEGER NOT NULL DEFAULT 0,
        stars INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS completed_lessons (
        id TEXT PRIMARY KEY,
        lesson_id TEXT NOT NULL UNIQUE,
        course_id TEXT NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS star_history (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount INTEGER NOT NULL DEFAULT 0,
        reason TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS downloaded_courses (
        course_id TEXT PRIMARY KEY,
        course_data TEXT NOT NULL,
        downloaded_at TEXT NOT NULL,
        source TEXT NOT NULL DEFAULT 'github'
      )
    ''');
  }

  static List<String> get tableNames => [
    'users', 'progress', 'achievements', 'shop_items',
    'follow_requests', 'job_applications', 'bookmarks',
    'lesson_notes', 'downloads', 'reviews', 'certificates',
    'game_progress', 'completed_lessons', 'star_history', 'downloaded_courses'
  ];
}

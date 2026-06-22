import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'database_tables.dart';
import 'database_seeder.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database?> get database async {
    if (_database != null) return _database;

    if (kIsWeb) {
      try {
        _database = await _initDB('code_master.db');
      } catch (e) {
        debugPrint('Web database not available, continuing without local DB: $e');
      }
      return _database;
    }

    _database = await _initDB('code_master.db');

    if (_database != null) {
      try {
        final List<Map<String, dynamic>> maps = await _database!.rawQuery('SELECT COUNT(*) as count FROM users');
        final int count = maps.isEmpty ? 0 : (maps.first['count'] as int);
        if (count == 0) {
          debugPrint('⚠️ Database empty. Initializing schema...');
          await _wipeDatabase(_database!);
          await _createDB(_database!, 1);
        }
      } catch (e) {
        debugPrint('⚠️ Database tables missing. Initializing...');
        await _wipeDatabase(_database!);
        await _createDB(_database!, 1);
      }
    }

    return _database;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _wipeDatabase(Database db) async {
    for (var table in DatabaseTables.tableNames) {
      try {
        await db.execute('DROP TABLE IF EXISTS $table');
      } catch (e) {
        debugPrint('Error dropping table $table: $e');
      }
    }
  }

  Future _createDB(Database db, int version) async {
    await DatabaseTables.createTables(db);
    await DatabaseSeeder.seedDatabase(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS downloaded_courses (
          course_id TEXT PRIMARY KEY,
          course_data TEXT NOT NULL,
          downloaded_at TEXT NOT NULL,
          source TEXT NOT NULL DEFAULT 'github'
        )
      ''');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS course_certificates (
          id TEXT PRIMARY KEY,
          course_id TEXT NOT NULL,
          course_name TEXT NOT NULL,
          user_name TEXT NOT NULL,
          completion_date TEXT NOT NULL,
          certificate_id TEXT NOT NULL UNIQUE
        )
      ''');
    }
  }

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return db!.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return db!.query(table, where: where, whereArgs: whereArgs);
  }

  Future<int> update(String table, Map<String, dynamic> data, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return db!.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return db!.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<int> rawInsert(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return db!.rawInsert(sql, arguments);
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return db!.rawQuery(sql, arguments);
  }

  Future<int> rawUpdate(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return db!.rawUpdate(sql, arguments);
  }

  Future<int> rawDelete(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return db!.rawDelete(sql, arguments);
  }
}

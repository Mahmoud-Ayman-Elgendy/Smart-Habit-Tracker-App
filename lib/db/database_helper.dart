import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/habit.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  static const _createSql = '''
    CREATE TABLE habits(
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT,
      category TEXT,
      icon_index INTEGER NOT NULL DEFAULT 0,
      is_done INTEGER NOT NULL DEFAULT 0,
      created_at TEXT
    )
  ''';

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'habits.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) => db.execute(_createSql),
      onUpgrade: (db, oldVersion, newVersion) async {
        // v1 -> v2: new schema (text ids, user_id, icon_index)
        await db.execute('DROP TABLE IF EXISTS habits');
        await db.execute(_createSql);
      },
    );
  }

  // CREATE / UPDATE
  Future<void> upsert(String userId, Habit habit) async {
    final db = await database;
    await db.insert(
      'habits',
      {...habit.toMap(), 'user_id': userId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ
  Future<List<Habit>> getAll(String userId) async {
    final db = await database;
    final rows = await db.query(
      'habits',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Habit.fromMap).toList();
  }

  // DELETE
  Future<void> delete(String userId, String id) async {
    final db = await database;
    await db.delete('habits',
        where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
  }
}

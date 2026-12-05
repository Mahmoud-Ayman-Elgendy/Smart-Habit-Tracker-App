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

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'habits.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            category TEXT,
            is_done INTEGER NOT NULL DEFAULT 0,
            created_at TEXT
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> insert(Habit habit) async {
    final db = await database;
    return db.insert('habits', habit.toMap()..remove('id'));
  }

  // READ
  Future<List<Habit>> getAll() async {
    final db = await database;
    final rows = await db.query('habits', orderBy: 'id DESC');
    return rows.map(Habit.fromMap).toList();
  }

  // UPDATE
  Future<int> update(Habit habit) async {
    final db = await database;
    return db.update('habits', habit.toMap(),
        where: 'id = ?', whereArgs: [habit.id]);
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }
}

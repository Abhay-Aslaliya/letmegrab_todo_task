import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/todo_model.dart';

class DBService {
  static Database? _db;
  static const String tableName = "todos";

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    String path = join(dbPath, "todos.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE $tableName(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          description TEXT,
          totalSeconds INTEGER,
          remainingSeconds INTEGER,
          status TEXT,
          isRunning INTEGER
        )
        ''');
      },
    );
  }

  static Future<int> insert(TodoModel todo) async {
    final db = await database;
    return await db.insert(tableName, todo.toMap());
  }

  static Future<List<TodoModel>> getTodos() async {
    final db = await database;
    final result = await db.query(tableName);
    return result.map((e) => TodoModel.fromMap(e)).toList();
  }

  static Future<int> update(TodoModel todo) async {
    final db = await database;
    return await db.update(tableName, todo.toMap(),
        where: "id = ?", whereArgs: [todo.id]);
  }

  static Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(tableName, where: "id = ?", whereArgs: [id]);
  }
}

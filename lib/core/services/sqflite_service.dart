import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:tasky/models/task_model.dart';

class SqfliteService {
  static final SqfliteService _instance = SqfliteService._internal();
  factory SqfliteService() => _instance;
  SqfliteService._internal();

  static Database? _database;
  static bool _initializing = false;

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    // Simple race condition prevention
    while (_initializing) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (_database != null) return _database!;
    }

    if (_database == null) {
      _initializing = true;
      try {
        _database = await _initDatabase();
      } finally {
        _initializing = false;
      }
    }
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'tasky.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY,
            taskName TEXT,
            taskDescription TEXT,
            isHighPriority INTEGER,
            isDone INTEGER
          )
        ''');
      },
    );
  }

  Future<void> insertTask(TaskModel task) async {
    final db = await database;
    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TaskModel>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) {
      return TaskModel.fromJson(maps[i]);
    });
  }

  Future<void> updateTask(TaskModel task) async {
    final db = await database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearTasks() async {
    final db = await database;
    await db.delete('tasks');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}

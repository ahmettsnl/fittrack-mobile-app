import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('workout_logger.db');
    return _database!;
  }

  Future<void> clearStats() async {
    final db = await database;
    await db.delete("daily_stats");
  }

  Future<List<Map<String, dynamic>>> getLast7Days() async {
    final db = await database;

    return await db.query(
      "daily_stats",
      orderBy: "date DESC",
      limit: 7,
    );
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,

      onCreate: (db, version) async {
        await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        bodyPart TEXT,
        target TEXT,
        gifUrl TEXT
      )
    ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
        CREATE TABLE favorites (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          bodyPart TEXT,
          target TEXT,
          gifUrl TEXT
        )
      ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
  CREATE TABLE daily_stats (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT UNIQUE,
    food INTEGER,
    exercise INTEGER
  )
  ''');
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE routines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        routine_name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        routine_id INTEGER NOT NULL,
        exercise_name TEXT NOT NULL,  
        sets INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        FOREIGN KEY (routine_id) REFERENCES routines (id)
      )
    ''');

    await db.execute('''
CREATE TABLE favorites (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  bodyPart TEXT,
  target TEXT,
  gifUrl TEXT
)
''');

    await db.execute('''
CREATE TABLE daily_stats (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT UNIQUE,
  food INTEGER,
  exercise INTEGER,
  weight REAL
)
''');
  }

  Future<void> addFavorite(Map<String, dynamic> exercise) async {
    final db = await instance.database;
    await db.insert('favorites', exercise);
  }

  Future<void> removeFavorite(String name) async {
    final db = await instance.database;
    await db.delete(
      'favorites',
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await instance.database;
    return await db.query('favorites');
  }

  Future<int> insertRoutine(String routineName) async {
    final db = await instance.database;
    return await db.insert('routines', {
      'routine_name': routineName,
    });
  }

  Future<int> insertExercise({
    required int routineId,
    required String exerciseName,
    required int sets,
    required int reps,
  }) async {
    final db = await instance.database;
    return await db.insert('exercises', {
      'routine_id': routineId,
      'exercise_name': exerciseName,
      'sets': sets,
      'reps': reps,
    });
  }

  Future<List<Map<String, dynamic>>> getRoutines() async {
    final db = await instance.database;
    return await db.query('routines');
  }

  Future<List<Map<String, dynamic>>> getExercisesByRoutine(int routineId) async {
    final db = await instance.database;
    return await db.query(
      'exercises',
      where: 'routine_id = ?',
      whereArgs: [routineId],
    );
  }

  Future<int> deleteRoutine(int routineId) async {
    final db = await instance.database;

    await db.delete(
      'exercises',
      where: 'routine_id = ?',
      whereArgs: [routineId],
    );

    return await db.delete(
      'routines',
      where: 'id = ?',
      whereArgs: [routineId],
    );
  }

  Future<int> deleteExercise(int exerciseId) async {
    final db = await instance.database;
    return await db.delete(
      'exercises',
      where: 'id = ?',
      whereArgs: [exerciseId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllStats() async {
    final db = await database;

    return await db.query(
      "daily_stats",
      orderBy: "date DESC",
    );
  }
}
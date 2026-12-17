import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/question.dart';
import 'seed_questions.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _openDatabase();
    return _db!;
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, 'riyahin.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE questions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            subcategory TEXT,
            difficulty TEXT NOT NULL,
            ageGroup TEXT NOT NULL,
            type TEXT NOT NULL,
            text TEXT NOT NULL,
            options TEXT NOT NULL,
            correctIndex INTEGER NOT NULL,
            explanation TEXT NOT NULL,
            source TEXT
          )
        ''');
        final batch = db.batch();
        for (final question in seedQuestions) {
          batch.insert('questions', question.toMap());
        }
        await batch.commit(noResult: true);
      },
    );
  }

  Future<List<Question>> getByCategory(
    String category, {
    int limit = 10,
  }) async {
    final db = await database;
    final rows = await db.query(
      'questions',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'RANDOM()',
      limit: limit,
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<Map<String, int>> getCategoriesCount() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT category, COUNT(*) AS total FROM questions GROUP BY category ORDER BY category',
    );
    return {
      for (final row in rows)
        row['category'] as String: (row['total'] as int),
    };
  }

  Future<List<Question>> getRandom({int limit = 10}) async {
    final db = await database;
    final rows = await db.query(
      'questions',
      orderBy: 'RANDOM()',
      limit: limit,
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<int> insert(Question question) async {
    final db = await database;
    final map = question.toMap()..remove('id');
    return db.insert('questions', map);
  }
}

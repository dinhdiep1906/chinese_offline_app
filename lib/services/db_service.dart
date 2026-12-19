import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbDir = await getDatabasesPath();
    final path = join(dbDir, 'chinese_offline.db');

    if (!await databaseExists(path)) {
      await Directory(dirname(path)).create(recursive: true);
      final data = await rootBundle.load('assets/chinese_offline.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(path).writeAsBytes(bytes, flush: true);
    }
    return await openDatabase(path);
  }

  static Future<List<Map<String, dynamic>>> getLessons() async {
    final db = await database;
    return await db.query('lessons', orderBy: 'id ASC');
  }

  static Future<List<Map<String, dynamic>>> getVocabByLesson(int lessonId) async {
    final db = await database;
    return await db.query('vocab', where: 'lesson_id = ?', whereArgs: [lessonId]);
  }

  static Future<List<Map<String, dynamic>>> getDialoguesByLesson(int lessonId) async {
    final db = await database;
    return await db.query('dialogues', where: 'lesson_id = ?', whereArgs: [lessonId]);
  }

  static Future<List<Map<String, dynamic>>> getQuizzesByLesson(int lessonId) async {
    final db = await database;
    return await db.query('quizzes', where: 'lesson_id = ?', whereArgs: [lessonId]);
  }

  static Future<bool> completeLessonAndUnlockNext({
    required int lessonId,
    required int scorePercent,
  }) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE lessons SET best_score = MAX(best_score, ?) WHERE id = ?',
      [scorePercent, lessonId],
    );

    if (scorePercent >= 80) {
      await db.update(
        'lessons',
        {'is_unlocked': 1},
        where: 'id = ?',
        whereArgs: [lessonId + 1],
      );
      return true;
    }
    return false;
  }
}

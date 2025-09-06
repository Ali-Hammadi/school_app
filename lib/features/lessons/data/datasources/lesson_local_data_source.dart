import 'package:sqflite/sqflite.dart';

import 'package:tfouki/features/lessons/data/models/lesson.dart';

class LessonLocalDataSource {
  final Database database;

  LessonLocalDataSource(this.database);

  Future<List<LessonModel>> getLessonsBySubject(int subjectId) async {
    final results = await database.query(
      'lessons',
      where: 'subject_id = ?',
      whereArgs: [subjectId],
    );
    return results.map((map) => LessonModel.fromMap(map)).toList();
  }

  Future<void> updateLessonScore(int lessonId, int score) async {
    await database.update(
      'lessons',
      {'score': score},
      where: 'id = ?',
      whereArgs: [lessonId],
    );
  }
}

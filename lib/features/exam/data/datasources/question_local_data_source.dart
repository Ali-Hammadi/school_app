import 'package:sqflite/sqflite.dart';

class QuestionLocalDataSource {
  final Database database;

  QuestionLocalDataSource({required this.database});

  Future<List<Map<String, dynamic>>> getQuestionsByLessonIdRaw(
      int lessonId) async {
    return await database.query(
      'questions',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
    );
  }

  Future<void> updateQuestionStar(int questionId, bool starred) async {
    final int value = starred ? 1 : 0;
    await database.update(
      'questions',
      {'starred': value},
      where: 'id = ?',
      whereArgs: [questionId],
    );
  }
}

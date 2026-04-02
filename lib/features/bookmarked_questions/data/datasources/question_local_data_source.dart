// features/marked_questions/data/datasources/marked_questions_local_data_source.dart
import 'package:sqflite/sqflite.dart';
import 'package:tfouki/features/exam/data/models/question_model.dart';

abstract class MarkedQuestionsLocalDataSource {
  Future<List<QuestionModel>> getMarkedQuestionsBySubject(int subjectId);
}

class MarkedQuestionsLocalDataSourceImpl
    implements MarkedQuestionsLocalDataSource {
  final Database db;

  MarkedQuestionsLocalDataSourceImpl(this.db);

  @override
  Future<List<QuestionModel>> getMarkedQuestionsBySubject(int subjectId) async {
    final result = await db.rawQuery(
      '''
      SELECT q.*
      FROM questions q
      INNER JOIN lessons l ON q.lesson_id = l.id
      WHERE l.subject_id = ? AND q.starred = 1
      ORDER BY l.id ASC
    ''',
      [subjectId],
    );

    return result.map((map) => QuestionModel.fromMap(map)).toList();
  }
}

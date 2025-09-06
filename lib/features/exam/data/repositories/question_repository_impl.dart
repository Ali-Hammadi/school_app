import 'package:sqflite/sqflite.dart';
import 'package:tfouki/features/exam/domain/entities/question.dart';
import 'package:tfouki/features/exam/domain/repositories/question_repository.dart';
import 'package:tfouki/features/exam/data/models/question_model.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  final Database db;

  QuestionRepositoryImpl(this.db);

  @override
  Future<List<Question>> getQuestionsByLessonId(int lessonId) async {
    final result = await db.query(
      'questions',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
      // لم أضف orderBy بحسب طلبك
    );

    return result.map<Question>((m) => QuestionModel.fromMap(m)).toList();
  }

  @override
  Future<void> updateQuestionStar(int questionId, bool starred) async {
    final int value = starred ? 1 : 0;
    final count = await db.update(
      'questions',
      {'starred': value},
      where: 'id = ?',
      whereArgs: [questionId],
    );

    if (count == 0) {
      throw Exception('لم يتم تحديث أي صفوف للسؤال id=$questionId');
    }
  }
}

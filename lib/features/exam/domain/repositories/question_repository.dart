import 'package:tfouki/features/exam/domain/entities/question.dart';

abstract class QuestionRepository {
  Future<List<Question>> getQuestionsByLessonId(int lessonId);

  Future<void> updateQuestionStar(int questionId, bool starred);
}

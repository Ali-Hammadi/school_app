// features/marked_questions/domain/repositories/marked_questions_repository.dart
import 'package:tfouki/features/exam/domain/entities/question.dart';

abstract class MarkedQuestionsRepository {
  Future<List<Question>> getMarkedQuestionsBySubject(int subjectId);
}

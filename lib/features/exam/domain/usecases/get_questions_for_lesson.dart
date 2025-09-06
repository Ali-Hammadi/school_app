import 'package:tfouki/features/exam/domain/entities/question.dart';
import 'package:tfouki/features/exam/domain/repositories/question_repository.dart';

class GetQuestionsForLesson {
  final QuestionRepository repository;

  GetQuestionsForLesson(this.repository);

  Future<List<Question>> call(int lessonId) {
    return repository.getQuestionsByLessonId(lessonId);
  }
}

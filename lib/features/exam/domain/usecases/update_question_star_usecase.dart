import 'package:tfouki/features/exam/domain/repositories/question_repository.dart';

class UpdateQuestionStarUseCase {
  final QuestionRepository repository;

  UpdateQuestionStarUseCase(this.repository);

  Future<void> call(int questionId, bool starred) {
    return repository.updateQuestionStar(questionId, starred);
  }
}

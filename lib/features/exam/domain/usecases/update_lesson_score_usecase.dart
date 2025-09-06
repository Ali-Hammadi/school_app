import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';

class UpdateLessonScoreUseCase {
  final LessonRepository repository;

  UpdateLessonScoreUseCase(this.repository);

  Future<void> call(int lessonId, int score) {
    return repository.updateLessonScore(lessonId, score);
  }
}

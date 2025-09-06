import 'package:tfouki/features/lessons/domain/entities/lesson.dart';
import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';

class GetLessonsBySubject {
  final LessonRepository repository;

  GetLessonsBySubject(this.repository);

  Future<List<Lesson>> call(int subjectId) {
    return repository.getLessonsBySubject(subjectId);
  }
}

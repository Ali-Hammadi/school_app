import 'package:tfouki/features/lessons/data/datasources/lesson_local_data_source.dart';
import 'package:tfouki/features/lessons/domain/entities/lesson.dart';
import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  final LessonLocalDataSource localDataSource;

  LessonRepositoryImpl(this.localDataSource);

  @override
  Future<List<Lesson>> getLessonsBySubject(int subjectId) async {
    return await localDataSource.getLessonsBySubject(subjectId);
  }

  @override
  Future<void> updateLessonScore(int lessonId, int score) async {
    await localDataSource.updateLessonScore(lessonId, score);
  }
}

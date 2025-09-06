import 'package:tfouki/features/lessons/domain/entities/lesson.dart';

abstract class LessonRepository {
  Future<List<Lesson>> getLessonsBySubject(int subjectId);
  Future<void> updateLessonScore(int lessonId, int score);
}

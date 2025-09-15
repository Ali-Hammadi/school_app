import 'package:dartz/dartz.dart';
import 'package:tfouki/core/error/failures.dart';
import 'package:tfouki/features/lesson_video/domain/entities/lesson_video.dart';

abstract class LessonVideoRepository {
  Future<Either<Failure, List<LessonVideo>>> getLessonVideos(int lessonId);
}

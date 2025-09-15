import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:tfouki/core/error/failures.dart';
import 'package:tfouki/features/lesson_video/domain/entities/lesson_video.dart';
import 'package:tfouki/features/lesson_video/domain/repositories/lesson_video_repository.dart';

class GetLessonVideos {
  final LessonVideoRepository repository;

  GetLessonVideos(this.repository);

  Future<Either<Failure, List<LessonVideo>>> call(LessonVideosParams params) {
    return repository.getLessonVideos(params.lessonId);
  }
}

class LessonVideosParams extends Equatable {
  final int lessonId;

  const LessonVideosParams(this.lessonId);

  @override
  List<Object?> get props => [lessonId];
}

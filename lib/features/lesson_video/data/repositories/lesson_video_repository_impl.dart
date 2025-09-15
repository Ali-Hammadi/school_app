import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tfouki/core/error/failures.dart';
import 'package:tfouki/features/lesson_video/data/datasources/lesson_video_remote_data_source.dart';
import 'package:tfouki/features/lesson_video/domain/entities/lesson_video.dart';
import 'package:tfouki/features/lesson_video/domain/repositories/lesson_video_repository.dart';

class LessonVideoRepositoryImpl implements LessonVideoRepository {
  final LessonVideoRemoteDataSource remoteDataSource;

  LessonVideoRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<LessonVideo>>> getLessonVideos(
    int lessonId,
  ) async {
    try {
      final videos = await remoteDataSource.getLessonVideos(lessonId);
      return Right(videos);
    } on DioException catch (dioError) {
      return Left(ServerFailure.fromDioError(dioError));
    } catch (e) {
      return const Left(
        ServerFailure('Unexpected error occurred, please try again'),
      );
    }
  }
}

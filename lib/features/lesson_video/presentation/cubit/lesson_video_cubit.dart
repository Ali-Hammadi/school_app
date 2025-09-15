import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tfouki/features/lesson_video/domain/usecases/get_lesson_videos.dart';
import 'lesson_video_state.dart';

class LessonVideoCubit extends Cubit<LessonVideoState> {
  final GetLessonVideos getLessonVideos;

  LessonVideoCubit(this.getLessonVideos) : super(LessonVideoInitial());

  Future<void> fetchLessonVideos(int lessonId) async {
    emit(LessonVideoLoading());

    final result = await getLessonVideos(LessonVideosParams(lessonId));

    result.fold(
      (failure) => emit(LessonVideoError(failure.message)),
      (videos) => emit(LessonVideoLoaded(videos)),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:tfouki/features/lesson_video/domain/entities/lesson_video.dart';

abstract class LessonVideoState extends Equatable {
  const LessonVideoState();

  @override
  List<Object?> get props => [];
}

class LessonVideoInitial extends LessonVideoState {}

class LessonVideoLoading extends LessonVideoState {}

class LessonVideoLoaded extends LessonVideoState {
  final List<LessonVideo> videos;

  const LessonVideoLoaded(this.videos);

  @override
  List<Object?> get props => [videos];
}

class LessonVideoError extends LessonVideoState {
  final String message;

  const LessonVideoError(this.message);

  @override
  List<Object?> get props => [message];
}

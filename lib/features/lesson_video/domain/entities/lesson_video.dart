// lib/features/lesson_video/domain/entities/lesson_video.dart

import 'package:equatable/equatable.dart';

class LessonVideo extends Equatable {
  final int lessonId;
  final String title;
  final String videoId;
  final int part;

  const LessonVideo({
    required this.lessonId,
    required this.title,
    required this.videoId,
    required this.part,
  });

  @override
  List<Object?> get props => [lessonId, title, videoId, part];
}

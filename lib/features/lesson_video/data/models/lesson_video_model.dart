// lib/features/lesson_video/data/models/lesson_video_model.dart

import 'package:tfouki/features/lesson_video/domain/entities/lesson_video.dart';

class LessonVideoModel extends LessonVideo {
  const LessonVideoModel({
    required super.lessonId,
    required super.title,
    required super.videoId,
    required super.part,
  });

  /// Factory to create model from JSON (from Django API)
  factory LessonVideoModel.fromJson(Map<String, dynamic> json) {
    return LessonVideoModel(
      lessonId: json['lessonId'] as int,
      title: json['title'] as String,
      videoId: json['videoId'] as String,
      part: json['part'] as int,
    );
  }

  /// Convert model to JSON (for sending to API if needed)
  Map<String, dynamic> toJson() {
    return {
      'lessonId': lessonId,
      'title': title,
      'videoId': videoId,
      'part': part,
    };
  }
}

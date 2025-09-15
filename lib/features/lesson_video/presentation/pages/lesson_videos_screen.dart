import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tfouki/core/utils/consts/app_consts.dart';

import 'package:tfouki/features/lesson_video/presentation/cubit/lesson_video_cubit.dart';
import 'package:tfouki/features/lesson_video/presentation/cubit/lesson_video_state.dart';
import 'package:tfouki/features/lesson_video/presentation/pages/video_player_screen.dart';
import 'package:tfouki/features/exam/presentation/pages/exam_screen.dart';

class LessonVideosScreen extends StatelessWidget {
  final int lessonId;
  final String lessonName;

  const LessonVideosScreen({
    super.key,
    required this.lessonId,
    required this.lessonName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(lessonName), automaticallyImplyLeading: false),
      body: BlocBuilder<LessonVideoCubit, LessonVideoState>(
        builder: (context, state) {
          if (state is LessonVideoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is LessonVideoError) {
            return Center(
              child: Text(
                "خطأ: ${state.message}",
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.red),
              ),
            );
          } else if (state is LessonVideoLoaded) {
            final videos = state.videos;

            if (videos.isEmpty) {
              return const Center(child: Text("لا يوجد فيديوهات لهذا الدرس."));
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: videos.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final video = videos[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            color: Theme.of(context).primaryColor,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(AppConsts.radius),
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.play_circle_fill,
                            color: Theme.of(context).primaryColor,
                            size: 36,
                          ),
                          title: Text(
                            video.title,
                            style: theme.textTheme.titleMedium,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VideoPlayerScreen(
                                  videoId: video.videoId,
                                  lessonId: lessonId,
                                  lessonName: lessonName,
                                  videoName: video.title,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),

                // أزرار أسفل الصفحة
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('رجوع'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExamScreen(
                                  lessonId: lessonId,
                                  lessonName: lessonName,
                                ),
                              ),
                            );
                          },
                          child: const Text('اذهب للاختبار'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:vimeo_video_player/vimeo_video_player.dart';

import 'package:tfouki/features/exam/presentation/pages/exam_screen.dart';

class VideoPlayerScreen extends StatelessWidget {
  final int lessonId;
  final String videoId;
  final String lessonName;
  final String videoName;

  const VideoPlayerScreen({
    super.key,
    required this.videoId,
    required this.lessonName,
    required this.lessonId,
    required this.videoName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(videoName), automaticallyImplyLeading: false),
      body: SafeArea(
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: VimeoVideoPlayer(
                videoId: videoId,
                isAutoPlay: true,
                showControls: true,
                isLooping: false,
                isMuted: false,
                enableDNT: true,
              ),
            ),

            // وصف تحت الفيديو
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                'شاهد الفيديو جيدًا ثم اضغط "اذهب للاختبار" للبدء في أسئلة الدرس.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),

            const Spacer(),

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
        ),
      ),
    );
  }
}

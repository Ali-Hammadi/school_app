import 'package:flutter/material.dart';
import 'package:vimeo_video_player/vimeo_video_player.dart';

class VideoPlayerScreen extends StatelessWidget {
  final String videoId;
  final bool autoPlay;

  const VideoPlayerScreen({
    super.key,
    required this.videoId,
    this.autoPlay = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مشاهدة الفيديو'),
        centerTitle: theme.appBarTheme.centerTitle ?? true,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: VimeoVideoPlayer(
                videoId: videoId,
                isAutoPlay: autoPlay,
                showControls: true,
                isLooping: true,
                isMuted: true,

                enableDNT: true, // منع تتبع المشاهدة إن رغبت
              ),
            ),

            // مساحة لعنوان / وصف أو أزرار بسيطة
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('عنوان الفيديو', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'وصف قصير أو تعليمات للمستخدم.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            // زر إغلاق أو رجوع
            Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('رجوع'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

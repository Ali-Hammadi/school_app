import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tfouki/core/di_file/injection.dart' as di;
import 'package:tfouki/features/lesson_video/presentation/pages/lesson_videos_screen.dart';
import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:tfouki/features/lessons/presentation/cubit/lessons_cubit.dart';
import 'package:tfouki/features/lessons/presentation/widgets/custom_bottom_bar.dart';
import 'package:tfouki/features/lessons/presentation/widgets/lesson_card.dart';

class LessonsScreen extends StatelessWidget {
  final int subjectId;
  final String subjectName;

  const LessonsScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(subjectName),
        automaticallyImplyLeading: false,
      ),
      body: BlocProvider(
        create: (context) =>
            LessonsCubit(RepositoryProvider.of<LessonRepository>(context))
              ..loadLessons(subjectId),
        child: BlocBuilder<LessonsCubit, LessonsState>(
          builder: (context, state) {
            if (state is LessonsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is LessonsLoaded) {
              return ListView.builder(
                itemCount: state.lessons.length,
                itemBuilder: (context, index) {
                  final lesson = state.lessons[index];
                  return LessonCard(
                    name: lesson.name,
                    score: lesson.score,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) =>
                                di.createLessonVideoCubit()
                                  ..fetchLessonVideos(lesson.id),
                            child: LessonVideosScreen(
                              lessonId: lesson.id,
                              lessonName: lesson.name,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            } else if (state is LessonsError) {
              return Center(child: Text(state.message));
            } else {
              return const SizedBox();
            }
          },
        ),
      ),
      bottomNavigationBar: CustomBottomBar(),
    );
  }
}

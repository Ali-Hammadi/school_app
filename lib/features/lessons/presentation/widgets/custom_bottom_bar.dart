import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tfouki/features/bookmarked_questions/domain/repositories/question_repository.dart';
import 'package:tfouki/features/bookmarked_questions/presentation/cubit/marked_questions_cubit.dart';
import 'package:tfouki/features/bookmarked_questions/presentation/pages/bookmarked_questions_screen.dart';

class CustomBottomBar extends StatelessWidget {
  const CustomBottomBar({super.key});

  Widget _buildIcon({
    required BuildContext context,
    required String iconPath,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.all(0.0),
            child: FittedBox(fit: BoxFit.contain, child: Image.asset(iconPath)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      elevation: 8,
      color: Theme.of(context).cardColor,
      child: SizedBox(
        height: 60.0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _buildIcon(
                context: context,
                iconPath: 'assets/images/icons/notes.png',
                tooltip: 'Notes',
                onTap: () {
                  if (ModalRoute.of(context)?.settings.name != '/notes') {
                    Navigator.pushNamed(context, '/notes');
                  }
                },
              ),
            ),
            Expanded(
              child: _buildIcon(
                context: context,
                iconPath: 'assets/images/icons/golden_pages.png',
                tooltip: 'Home',
                onTap: () {
                  if (ModalRoute.of(context)?.settings.name != '/home') {
                    Navigator.pushNamed(context, '/home');
                  }
                },
              ),
            ),
            Expanded(
              child: _buildIcon(
                context: context,
                iconPath: 'assets/images/icons/stats.png',
                tooltip: 'Marked Questions',
                onTap: () {
                  // هنا الاستدعاء مع BlocProvider
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (context) =>
                            MarkedQuestionsCubit(
                              context.read<MarkedQuestionsRepository>(),
                            )..loadMarkedQuestions(
                              1,
                            ), // 👈 subjectId مؤقت (غيره حسب الشاشة الحالية)
                        child: const MarkedQuestionsScreen(subjectId: 1),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

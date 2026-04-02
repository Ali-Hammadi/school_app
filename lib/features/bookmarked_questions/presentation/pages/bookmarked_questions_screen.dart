// features/marked_questions/presentation/pages/marked_questions_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tfouki/features/exam/domain/entities/question.dart';
import '../cubit/marked_questions_cubit.dart';

class MarkedQuestionsScreen extends StatelessWidget {
  final int subjectId;

  const MarkedQuestionsScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("⭐ Marked Questions")),
      body: BlocBuilder<MarkedQuestionsCubit, MarkedQuestionsState>(
        builder: (context, state) {
          if (state is MarkedQuestionsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MarkedQuestionsLoaded) {
            if (state.questions.isEmpty) {
              return const Center(child: Text("No marked questions yet."));
            }
            return ListView.separated(
              itemCount: state.questions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final Question question = state.questions[index];
                return ListTile(
                  leading: const Icon(Icons.star, color: Colors.amber),
                  title: Text(question.questionText),
                  subtitle: Text("Lesson ID: ${question.lessonId}"),
                  onTap: () {
                    // ممكن لاحقاً تفتح صفحة تفصيلية للسؤال
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Question"),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(question.questionText),
                            const SizedBox(height: 10),
                            Text("A) ${question.optionA}"),
                            Text("B) ${question.optionB}"),
                            if (question.optionC != null)
                              Text("C) ${question.optionC}"),
                            if (question.optionD != null)
                              Text("D) ${question.optionD}"),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          } else if (state is MarkedQuestionsError) {
            return Center(child: Text("Error: ${state.message}"));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

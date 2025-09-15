import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/features/exam/presentation/cubit/exam_cubit.dart';
import 'package:tfouki/features/exam/presentation/widgets/question_card.dart';

class ExamScreen extends StatefulWidget {
  final int lessonId;
  final String lessonName;

  const ExamScreen({
    super.key,
    required this.lessonId,
    required this.lessonName,
  });

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  static const examDuration = Duration(minutes: 60);
  late Timer _timer;
  Duration _timeLeft = examDuration;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ExamCubit>();
    cubit.resetExam();
    cubit.loadQuestions(widget.lessonId);

    // مؤقّت العد التنازلي
    _timeLeft = examDuration;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final cubitState = context.read<ExamCubit>().state;

      // إذا انتهى الاختبار من الـ Cubit، نلغي المؤقّت
      if (cubitState.isFinished) {
        timer.cancel();
        setState(() {});
        return;
      }

      setState(() {
        _timeLeft = _timeLeft - const Duration(seconds: 1);
        if (_timeLeft.inSeconds <= 0) {
          _timeLeft = Duration.zero;
        }
      });

      if (_timeLeft.inSeconds == 0) {
        // لا نمرّر timer.cancel() هنا مرتين؛ _finishExam سيؤدي إلى وضع isFinished في الـ Cubit
        _finishExam();
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    // حماية إضافية: تأكد من أن الـ timer مفعل قبل الإلغاء
    try {
      _timer.cancel();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _finishExam() async {
    final cubit = context.read<ExamCubit>();
    try {
      await cubit.finishExam(widget.lessonId);
    } catch (e) {
      // عرض رسالة خطأ للمستخدم لو حصل خطأ غير متوقّع
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('فشل إنهاء الامتحان: $e')));
      }
    }
  }

  Color _getScoreColor(int score) {
    if (score == 100) return Colors.green;
    if (score >= 60) return Colors.yellow.shade700;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lessonName),
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: BlocBuilder<ExamCubit, ExamState>(
            builder: (context, state) {
              String timeText =
                  '${_timeLeft.inMinutes.toString().padLeft(2, '0')}:${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}';
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('الوقت المتبقي: $timeText'),
                    if (state.isFinished)
                      Text(
                        'النتيجة: ${state.score}%',
                        style: TextStyle(
                          color: _getScoreColor(state.score),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      body: BlocListener<ExamCubit, ExamState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage &&
            current.errorMessage != null,
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        child: BlocBuilder<ExamCubit, ExamState>(
          builder: (context, state) {
            // حالة التحميل الأولي
            if (state.isLoading && state.questions.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            // خطأ تحميل أولي بدون أسئلة
            if (state.errorMessage != null && state.questions.isEmpty) {
              return Center(
                child: Text(
                  'حدث خطأ أثناء تحميل الأسئلة:\n${state.errorMessage}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            if (state.questions.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد أسئلة متاحة لهذا الدرس.',
                  style: TextStyle(fontSize: 16),
                ),
              );
            }

            // عدّ الإجابات التي تخصّ الأسئلة الحالية فقط
            final answeredCount = state.questions
                .where((q) => state.answers.containsKey(q.id))
                .length;
            final progressValue = state.questions.isEmpty
                ? 0.0
                : (answeredCount / state.questions.length).clamp(0.0, 1.0);

            return Column(
              children: [
                LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 8,
                  color: Colors.blue,
                  backgroundColor: Colors.grey[300],
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: state.questions.length,
                    itemBuilder: (context, index) {
                      final question = state.questions[index];
                      final selectedAnswer = state.answers[question.id];

                      // حالة الحفظ لهذه السؤال
                      final bool isSaving = state.savingStarIds.contains(
                        question.id,
                      );

                      return QuestionCard(
                        question: question,
                        selectedAnswer: selectedAnswer,
                        isFinished: state.isFinished,
                        isSaving: isSaving,
                        onSelectAnswer: (option) {
                          context.read<ExamCubit>().selectAnswer(
                            question.id,
                            option,
                          );
                        },
                        onToggleStar: (newValue) async {
                          await context.read<ExamCubit>().toggleStar(
                            question.id,
                            newValue,
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: ElevatedButton(
                    onPressed: state.isFinished ? null : _finishExam,
                    child: const Text('إنهاء الامتحان'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tfouki/features/exam/domain/entities/question.dart';
import 'package:tfouki/features/exam/domain/usecases/get_questions_for_lesson.dart';
import 'package:tfouki/features/exam/domain/usecases/update_lesson_score_usecase.dart';
import 'package:tfouki/features/exam/domain/usecases/update_question_star_usecase.dart';

part 'exam_state.dart';

class ExamCubit extends Cubit<ExamState> {
  final GetQuestionsForLesson getQuestions;
  final UpdateLessonScoreUseCase updateScore;
  final UpdateQuestionStarUseCase updateQuestionStar;

  ExamCubit({
    required this.getQuestions,
    required this.updateScore,
    required this.updateQuestionStar,
  }) : super(ExamState.initial());

  void resetExam() {
    emit(ExamState.initial());
  }

  Future<void> loadQuestions(int lessonId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final questions = await getQuestions(lessonId);
      emit(state.copyWith(questions: questions, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        questions: [],
        isLoading: false,
        errorMessage: 'حدث خطأ أثناء تحميل الأسئلة: $e',
      ));
    }
  }

  void selectAnswer(int questionId, String option) {
    final newAnswers = Map<int, String>.from(state.answers);
    newAnswers[questionId] = option;
    emit(state.copyWith(answers: newAnswers));
  }

  /// يبدّل حالة النجمة (optimistic update) ثم يحفظها في DB.
  /// عند فشل الحفظ نرجع الـ state السابقة ونضع رسالة خطأ.
  Future<void> toggleStar(int questionId, bool newValue) async {
    // منع طلب مكرر على نفس السؤال أثناء الحفظ
    if (state.savingStarIds.contains(questionId)) return;

    final previousQuestions = List<Question>.from(state.questions);
    final previousSaving = Set<int>.from(state.savingStarIds);

    // optimistic update: نبدّل النجمة محليًا باستخدام copyWith
    final updatedQuestions = state.questions.map((q) {
      if (q.id == questionId) {
        return q.copyWith(starred: newValue);
      }
      return q;
    }).toList();

    // أضف id إلى مجموعة الحفظ
    final newSavingSet = Set<int>.from(state.savingStarIds)..add(questionId);

    emit(state.copyWith(
      questions: updatedQuestions,
      savingStarIds: newSavingSet,
      errorMessage: null,
    ));

    try {
      // استدعاء الـ usecase (قد يرمي استثناء في حالة فشل التحديث)
      await updateQuestionStar.call(questionId, newValue);

      // إزالة id من savingStarIds بعد النجاح
      final afterSaving = Set<int>.from(state.savingStarIds)
        ..remove(questionId);
      emit(state.copyWith(savingStarIds: afterSaving));
    } catch (e) {
      // rollback إلى الحالة السابقة (الأسئلة ومجموعة savingStarIds)
      emit(state.copyWith(
        questions: previousQuestions,
        savingStarIds: previousSaving,
        errorMessage: 'فشل تحديث النجمة: $e',
      ));
    }
  }

  Future<void> finishExam(int lessonId) async {
    int correct = 0;
    for (final question in state.questions) {
      final selected = state.answers[question.id];
      if (selected != null && selected == question.correctOption) {
        correct++;
      }
    }
    final score = state.questions.isNotEmpty
        ? ((correct / state.questions.length) * 100).toInt()
        : 0;

    try {
      await updateScore(lessonId, score);
    } catch (e) {
      // يمكن التعامل مع الخطأ إن رغبت
    }

    emit(state.copyWith(
      score: score,
      isFinished: true,
    ));
  }
}

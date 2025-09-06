part of 'exam_cubit.dart';

class ExamState {
  final List<Question> questions;
  final Map<int, String> answers;
  final bool isFinished;
  final int score;

  final bool isLoading;
  final String? errorMessage;

  /// مجموعة الـ question ids التي يجري حاليًا حفظ تغيير الـ starred لها
  final Set<int> savingStarIds;

  ExamState({
    required this.questions,
    required this.answers,
    required this.isFinished,
    required this.score,
    required this.isLoading,
    required this.errorMessage,
    required this.savingStarIds,
  });

  factory ExamState.initial() => ExamState(
        questions: [],
        answers: {},
        isFinished: false,
        score: 0,
        isLoading: false,
        errorMessage: null,
        savingStarIds: <int>{},
      );

  ExamState copyWith({
    List<Question>? questions,
    Map<int, String>? answers,
    bool? isFinished,
    int? score,
    bool? isLoading,
    String? errorMessage,
    Set<int>? savingStarIds,
  }) {
    return ExamState(
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      isFinished: isFinished ?? this.isFinished,
      score: score ?? this.score,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      savingStarIds: savingStarIds ?? this.savingStarIds,
    );
  }
}

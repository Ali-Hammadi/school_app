// features/marked_questions/presentation/cubit/marked_questions_state.dart
part of 'marked_questions_cubit.dart';

abstract class MarkedQuestionsState extends Equatable {
  const MarkedQuestionsState();

  @override
  List<Object?> get props => [];
}

class MarkedQuestionsInitial extends MarkedQuestionsState {}

class MarkedQuestionsLoading extends MarkedQuestionsState {}

class MarkedQuestionsLoaded extends MarkedQuestionsState {
  final List<Question> questions;

  const MarkedQuestionsLoaded(this.questions);

  @override
  List<Object?> get props => [questions];
}

class MarkedQuestionsError extends MarkedQuestionsState {
  final String message;

  const MarkedQuestionsError(this.message);

  @override
  List<Object?> get props => [message];
}

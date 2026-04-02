// features/marked_questions/presentation/cubit/marked_questions_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tfouki/features/bookmarked_questions/domain/repositories/question_repository.dart';
import 'package:tfouki/features/exam/domain/entities/question.dart';

part 'marked_questions_state.dart';

class MarkedQuestionsCubit extends Cubit<MarkedQuestionsState> {
  final MarkedQuestionsRepository repository;

  MarkedQuestionsCubit(this.repository) : super(MarkedQuestionsInitial());

  Future<void> loadMarkedQuestions(int subjectId) async {
    emit(MarkedQuestionsLoading());
    try {
      final questions = await repository.getMarkedQuestionsBySubject(subjectId);
      emit(MarkedQuestionsLoaded(questions));
    } catch (e) {
      emit(MarkedQuestionsError(e.toString()));
    }
  }
}

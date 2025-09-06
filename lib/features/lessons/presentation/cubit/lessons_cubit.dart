import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/features/lessons/domain/entities/lesson.dart';
import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';

part 'lessons_state.dart';

class LessonsCubit extends Cubit<LessonsState> {
  final LessonRepository repository;

  LessonsCubit(this.repository) : super(LessonsInitial());

  Future<void> loadLessons(int subjectId) async {
    emit(LessonsLoading());
    try {
      final lessons = await repository.getLessonsBySubject(subjectId);
      emit(LessonsLoaded(lessons));
    } catch (e) {
      emit(LessonsError('فشل تحميل الدروس: $e'));
    }
  }
}

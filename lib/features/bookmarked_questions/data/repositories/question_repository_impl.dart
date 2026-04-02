// features/exam/data/repositories/question_repository_impl.dart
import 'package:tfouki/features/bookmarked_questions/domain/repositories/question_repository.dart';
import 'package:tfouki/features/exam/domain/entities/question.dart';

import '../datasources/question_local_data_source.dart';

class MarkedQuestionsRepositoryImpl implements MarkedQuestionsRepository {
  final MarkedQuestionsLocalDataSource localDataSource;

  MarkedQuestionsRepositoryImpl(this.localDataSource);

  @override
  Future<List<Question>> getMarkedQuestionsBySubject(int subjectId) async {
    return await localDataSource.getMarkedQuestionsBySubject(subjectId);
  }
}

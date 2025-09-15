import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:tfouki/core/config/routers/app_router.dart';
import 'package:tfouki/core/config/themes/theme_cache_helper.dart';
import 'package:tfouki/core/config/themes/theme_cubit/theme_cubit.dart';
import 'package:tfouki/core/di_file/injection.dart' as di;
import 'package:tfouki/core/database/app_database.dart';

import 'package:tfouki/features/auth/presentation/pages/auth_gate.dart';

import 'package:tfouki/features/exam/domain/repositories/question_repository.dart';
import 'package:tfouki/features/exam/data/repositories/question_repository_impl.dart';
import 'package:tfouki/features/exam/domain/usecases/get_questions_for_lesson.dart';
import 'package:tfouki/features/exam/domain/usecases/update_lesson_score_usecase.dart';
import 'package:tfouki/features/exam/domain/usecases/update_question_star_usecase.dart';
import 'package:tfouki/features/exam/presentation/cubit/exam_cubit.dart';

import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:tfouki/features/lessons/data/datasources/lesson_local_data_source.dart';
import 'package:tfouki/features/lessons/data/repositories/lesson_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final db = await AppDatabase.instance;
    final lessonLocalDataSource = LessonLocalDataSource(db);

    await di.setupAuthModule();
    await di.setupLessonVideoModule();

    runApp(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LessonRepository>(
            create: (_) => LessonRepositoryImpl(lessonLocalDataSource),
          ),
          RepositoryProvider<QuestionRepository>(
            create: (_) => QuestionRepositoryImpl(db),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>(
              create: (_) => ThemeCubit(ThemeCacheHelper())..loadTheme(),
            ),
            BlocProvider<ExamCubit>(
              create: (context) => ExamCubit(
                getQuestions: GetQuestionsForLesson(
                  RepositoryProvider.of<QuestionRepository>(context),
                ),
                updateScore: UpdateLessonScoreUseCase(
                  RepositoryProvider.of<LessonRepository>(context),
                ),
                updateQuestionStar: UpdateQuestionStarUseCase(
                  RepositoryProvider.of<QuestionRepository>(context),
                ),
              ),
            ),
            BlocProvider.value(value: di.authCubit),
            BlocProvider.value(value: di.lessonVideoCubit),
          ],
          child: const MyApp(),
        ),
      ),
    );
  } catch (e, st) {
    debugPrint('Fatal init error: $e\n$st');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('فشل تهيئة التطبيق. حاول إعادة التشغيل.\n\n$e'),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return MaterialApp(
          title: 'Tfouki',
          theme: state.themeData,
          debugShowCheckedModeBanner: false,
          home: const AuthGate(),
          onGenerateRoute: RouteGenerator.generateRoute,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale == null) return const Locale('ar');
            for (var supported in supportedLocales) {
              if (supported.languageCode == locale.languageCode) {
                return supported;
              }
            }
            return const Locale('ar');
          },
        );
      },
    );
  }
}

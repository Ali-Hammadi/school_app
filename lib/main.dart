import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:tfouki/core/config/routers/app_router.dart';
import 'package:tfouki/core/config/themes/theme_cache_helper.dart';
import 'package:tfouki/core/config/themes/theme_cubit/theme_cubit.dart';
import 'package:tfouki/core/di_file/injection.dart' as di;
import 'package:tfouki/core/database/app_database.dart';

import 'package:tfouki/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:tfouki/features/auth/presentation/cubit/auth_state.dart';
import 'package:tfouki/features/auth/presentation/pages/register_screen.dart';

import 'package:tfouki/features/exam/domain/repositories/question_repository.dart';
import 'package:tfouki/features/exam/data/repositories/question_repository_impl.dart';
import 'package:tfouki/features/exam/domain/usecases/get_questions_for_lesson.dart';
import 'package:tfouki/features/exam/domain/usecases/update_lesson_score_usecase.dart';
import 'package:tfouki/features/exam/domain/usecases/update_question_star_usecase.dart';
import 'package:tfouki/features/exam/presentation/cubit/exam_cubit.dart';

import 'package:tfouki/features/home/presentation/pages/home_screen.dart';
import 'package:tfouki/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:tfouki/features/lessons/data/datasources/lesson_local_data_source.dart';
import 'package:tfouki/features/lessons/data/repositories/lesson_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 0) تهيئة قاعدة البيانات (نفس منطق التطبيق الأول)
  final db = await AppDatabase.instance;

  // 1) إنشاء الـ local data source الخاص بالـ lessons
  final lessonLocalDataSource = LessonLocalDataSource(db);

  // 2) تهيئة الـ Dependency Injection (كما كان موجوداً)
  di.setupAuthModule();

  // 3) تشغيل التطبيق: أولاً نسجّل الـ repositories ثم البلوكس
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
          // authCubit مهيأ مُسبقاً في DI — نمرّر قيمته عبر BlocProvider.value
          BlocProvider.value(value: di.authCubit),
        ],
        child: const MyApp(),
      ),
    ),
  );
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
          // نستخدم AuthGate لانتقاء الشاشة الأولية بناءً على حالة المصادقة
          home: const AuthGate(),
          onGenerateRoute: RouteGenerator.generateRoute,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}

/// AuthGate: شاشة وسيطة تتحقق من حالة الجلسة عند الإقلاع
/// وتعرض شاشة التحميل / الهوم / التسجيل حسب الحالة.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // نضمن استدعاء checkAuthStatus مرة واحدة فقط بعد أن يصبح الـ BlocProvider متاحًا
    if (!_initialized) {
      // استدعاء الفحص المباشر من cubit المُمرّر عبر DI
      context.read<AuthCubit>().checkAuthStatus();
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        // أثناء الفحص/التحميل: شاشة تحميل بسيطة (يمكن استبدالها بسلاش أفضل)
        if (state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // إذا المصادقة ناجحة، اعرض Home
        if (state is AuthAuthenticated) {
          return HomeScreen();
        }

        // الحالة الافتراضية: غير مصادق -> عرض شاشة التسجيل (أو يمكنك عرض شاشة الدخول)
        return const RegisterScreen();
      },
    );
  }
}

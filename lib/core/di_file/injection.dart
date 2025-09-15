// lib/core/di_file/injection.dart
// Central simple DI module (no external DI package).
// استدعِ setupAuthModule() و/أو setupLessonVideoModule() قبل runApp() حسب الحاجة.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import 'package:tfouki/core/network/api_client.dart';
import 'package:tfouki/core/storage/token_storage.dart';

// auth imports
import 'package:tfouki/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tfouki/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tfouki/features/auth/domain/repositories/auth_repository.dart';
import 'package:tfouki/features/auth/domain/usecases/get_profile.dart';
import 'package:tfouki/features/auth/domain/usecases/login.dart';
import 'package:tfouki/features/auth/domain/usecases/logout.dart';
import 'package:tfouki/features/auth/domain/usecases/register.dart';
import 'package:tfouki/features/auth/presentation/cubit/auth_cubit.dart';

// lesson video imports
import 'package:tfouki/core/network/endpoints.dart';
import 'package:tfouki/features/lesson_video/data/datasources/lesson_video_remote_data_source.dart';
import 'package:tfouki/features/lesson_video/data/repositories/lesson_video_repository_impl.dart';
import 'package:tfouki/features/lesson_video/domain/repositories/lesson_video_repository.dart';
import 'package:tfouki/features/lesson_video/domain/usecases/get_lesson_videos.dart';
import 'package:tfouki/features/lesson_video/presentation/cubit/lesson_video_cubit.dart';

/// -----------------------------
/// Auth module singletons
/// -----------------------------
late TokenStorage tokenStorage;
late ApiClient apiClient;
late AuthRemoteDataSource authRemoteDataSource;
late AuthRepository authRepository;

late LoginUseCase loginUseCase;
late RegisterUseCase registerUseCase;
late LogoutUseCase logoutUseCase;
late GetProfileUseCase getProfileUseCase;

late AuthCubit authCubit;

bool _isAuthModuleInitialized = false;

/// استدعِ هذه الدالة مرة واحدة قبل runApp()
Future<void> setupAuthModule() async {
  if (_isAuthModuleInitialized) return;

  // 1) Token storage
  tokenStorage = TokenStorage(const FlutterSecureStorage());

  // 2) ApiClient (مركزي)
  apiClient = ApiClient(tokenStorage: tokenStorage);

  // 3) Remote data source
  authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient);

  // 4) Repository
  authRepository = AuthRepositoryImpl(
    remote: authRemoteDataSource,
    tokenStorage: tokenStorage,
  );

  // 5) Usecases
  loginUseCase = LoginUseCase(authRepository);
  registerUseCase = RegisterUseCase(authRepository);
  logoutUseCase = LogoutUseCase(authRepository);
  getProfileUseCase = GetProfileUseCase(authRepository);

  // 6) Cubit (singleton)
  authCubit = AuthCubit(
    loginUseCase: loginUseCase,
    registerUseCase: registerUseCase,
    logoutUseCase: logoutUseCase,
    getProfileUseCase: getProfileUseCase,
  );

  _isAuthModuleInitialized = true;
}

/// بديل factory: إنشاء AuthCubit مستقل (لو أردت Cubit محلي داخل BlocProvider)
AuthCubit createAuthCubit() {
  final tokenSt = TokenStorage(const FlutterSecureStorage());
  final client = ApiClient(tokenStorage: tokenSt);
  final remote = AuthRemoteDataSourceImpl(client);
  final repo = AuthRepositoryImpl(remote: remote, tokenStorage: tokenSt);

  return AuthCubit(
    loginUseCase: LoginUseCase(repo),
    registerUseCase: RegisterUseCase(repo),
    logoutUseCase: LogoutUseCase(repo),
    getProfileUseCase: GetProfileUseCase(repo),
  );
}

/// تنظيف الموارد (اختياري)
Future<void> disposeAuthModule({bool clearToken = false}) async {
  if (!_isAuthModuleInitialized) return;

  try {
    await authCubit.close();
  } catch (_) {}

  if (clearToken) {
    try {
      await tokenStorage.clear();
    } catch (_) {}
  }

  _isAuthModuleInitialized = false;
}

/// -----------------------------
/// Lesson Video module (new)
/// -----------------------------
late Dio _lessonVideoDio;
late LessonVideoRemoteDataSource lessonVideoRemoteDataSource;
late LessonVideoRepository lessonVideoRepository;
late GetLessonVideos getLessonVideos;
late LessonVideoCubit lessonVideoCubit;

bool _isLessonVideoModuleInitialized = false;

/// استدعِ هذه الدالة مرة واحدة قبل runApp() إن رغبت في تهيئة singleton
Future<void> setupLessonVideoModule() async {
  if (_isLessonVideoModuleInitialized) return;

  // يمكنك استبدال Dio بقاعدة ApiClient إذا رغبت (إعادة استخدام apiClient)
  _lessonVideoDio = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      headers: {"Content-Type": "application/json"},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  lessonVideoRemoteDataSource = LessonVideoRemoteDataSourceImpl(
    dio: _lessonVideoDio,
  );

  lessonVideoRepository = LessonVideoRepositoryImpl(
    remoteDataSource: lessonVideoRemoteDataSource,
  );

  getLessonVideos = GetLessonVideos(lessonVideoRepository);

  // optional: cubit singleton
  lessonVideoCubit = LessonVideoCubit(getLessonVideos);

  _isLessonVideoModuleInitialized = true;
}

/// Factory: إنشاء Cubit جديد (مفيد لو أردت Cubit محلي لكل شاشة)
LessonVideoCubit createLessonVideoCubit() {
  final localDio = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      headers: {"Content-Type": "application/json"},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  final remote = LessonVideoRemoteDataSourceImpl(dio: localDio);
  final repo = LessonVideoRepositoryImpl(remoteDataSource: remote);
  final uc = GetLessonVideos(repo);
  return LessonVideoCubit(uc);
}

/// تنظيف موارد الـ lesson video module (اختياري)
Future<void> disposeLessonVideoModule() async {
  try {
    await lessonVideoCubit.close();
  } catch (_) {}
  _isLessonVideoModuleInitialized = false;
}

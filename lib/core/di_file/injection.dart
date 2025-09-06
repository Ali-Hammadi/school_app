// lib/di/di.dart
// تهيئة تبعيات بسيطة بدون حزم DI خارجية.
// استخدم setupAuthModule() مرة واحدة قبل runApp().
// createAuthCubit() متوفر كبديل لإنشاء Cubit مستقل (مثلاً داخل BlocProvider).

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:tfouki/core/network/api_client.dart';
import 'package:tfouki/core/storage/token_storage.dart';
import 'package:tfouki/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tfouki/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tfouki/features/auth/domain/repositories/auth_repository.dart';
import 'package:tfouki/features/auth/domain/usecases/get_profile.dart';
import 'package:tfouki/features/auth/domain/usecases/login.dart';
import 'package:tfouki/features/auth/domain/usecases/logout.dart';
import 'package:tfouki/features/auth/domain/usecases/register.dart';
import 'package:tfouki/features/auth/presentation/cubit/auth_cubit.dart';

/// المتغيرات المنشأة كـ singletons عبر هذه الوحدة.
/// ملاحظة: نستخدم 'late' لكن نحمي الوصول عبر _isInitialized.
late TokenStorage tokenStorage;
late ApiClient apiClient;
late AuthRemoteDataSource authRemoteDataSource;
late AuthRepository authRepository;

late LoginUseCase loginUseCase;
late RegisterUseCase registerUseCase;
late LogoutUseCase logoutUseCase;
late GetProfileUseCase getProfileUseCase;

/// الـ Cubit العام (singleton) — سيتم تهيئته في setupAuthModule()
late AuthCubit authCubit;

/// حارس لمنع تهيئة مكررة أو الوصول قبل التهيئة
bool _isInitialized = false;

/// استدعِ هذه الدالة مرة واحدة قبل runApp()
/// مثال: await setupAuthModule();
Future<void> setupAuthModule() async {
  if (_isInitialized) return; // تجنّب تهيئة مكررة

  // 1) Token storage (يستخدم FlutterSecureStorage داخلياً)
  tokenStorage = TokenStorage(const FlutterSecureStorage());

  // 2) ApiClient الذي يضيف الـ token header تلقائياً إن وجد
  apiClient = ApiClient(tokenStorage: tokenStorage);

  // 3) Remote data source يعتمد الآن على ApiClient (ليس Dio)
  //    — هذا يسمح بمركزية التعامل مع Authorization header و 401 و تحويل الأخطاء.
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

  _isInitialized = true;
}

/// بديل: إن أردت أن يُنشئ BlocProvider نسخة جديدة بدلاً من استخدام singleton
/// مناسب للـ widget trees التي تريد Cubit مستقل لكل Provider.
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

/// لو أردت مسح الموارد (مثلاً في اختبارات أو عند إعادة التهيئة)
Future<void> disposeModule({bool clearToken = false}) async {
  if (!_isInitialized) return;

  try {
    // اغلق الـ Cubit إذا كان لا يزال شغّالاً
    await authCubit.close();
  } catch (_) {}

  if (clearToken) {
    try {
      await tokenStorage.clear();
    } catch (_) {}
  }

  _isInitialized = false;
}

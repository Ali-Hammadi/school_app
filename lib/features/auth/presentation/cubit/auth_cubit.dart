// تعديل سلوكي: لا نُصدر AuthUnauthenticated مباشرة بعد AuthFailure
// حتى لا نُخفي رسالة الخطأ من الـ UI. المسؤولية لتحويل الشاشة تترك للـ UI
// أو يمكن إضافة حقل في حالة الفشل يدل متى يجب التنقل.
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/core/error/failures.dart' as failures;
import 'package:tfouki/features/auth/domain/entities/student.dart';
import 'package:tfouki/features/auth/domain/usecases/get_profile.dart';
import 'package:tfouki/features/auth/domain/usecases/login.dart';
import 'package:tfouki/features/auth/domain/usecases/logout.dart';
import 'package:tfouki/features/auth/domain/usecases/register.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final GetProfileUseCase getProfileUseCase;

  AuthCubit({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.getProfileUseCase,
  }) : super(AuthInitial());

  //----------------------------------------------------------------------------
  /// اختبار حالة التسجيل
  Future<void> checkAuthStatus() async {
    emit(AuthLoading());

    final Either<failures.Failure, Student?> result = await getProfileUseCase();

    result.fold(
      (failure) {
        // أي فشل نعتبره غير مصادق؛ لكن نبقي الرسالة متاحة عبر
        // AuthFailure
        // إن أردنا
        emit(AuthUnauthenticated());
      },
      (user) {
        if (user != null) {
          emit(UnRegisteredAccount());
        } else {
          emit(AuthUnauthenticated());
        }
      },
    );
  }

  //----------------------------------------------------------------------------
  /// تسجيل الدخول
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    final Either<failures.Failure, Student> result = await loginUseCase(
      email,
      password,
    );

    result.fold(
      (failure) {
        // نُصدر حالة الفشل فقط —
        // لا ننتقل تلقائياً إلى
        // unauthenticated
        // حتى يقرر الواجهة ذلك
        emit(AuthFailure(_mapFailureToMessage(failure)));
      },
      (user) {
        emit(AuthAuthenticated(user));
      },
    );
  }

  //----------------------------------------------------------------------------
  /// إنشاء حساب لأول مرة
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());

    final Either<failures.Failure, Student> result = await registerUseCase(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );

    result.fold(
      (failure) {
        emit(AuthFailure(_mapFailureToMessage(failure)));
      },
      (user) {
        emit(UnRegisteredAccount());
      },
    );
  }

  //----------------------------------------------------------------------------
  /// تسجيل الخروج من الحساب
  Future<void> logout() async {
    emit(AuthLoading());

    final Either<failures.Failure, Unit> result = await logoutUseCase();

    result.fold(
      (failure) {
        emit(AuthFailure(_mapFailureToMessage(failure)));
      },
      (_) {
        emit(AuthUnauthenticated());
      },
    );
  }

  //----------------------------------------------------------------------------
  String _mapFailureToMessage(failures.Failure failure) {
    if (failure is failures.AuthFailure) return failure.message;
    if (failure is failures.ServerFailure) {
      return failure.message;
    }
    return failure.message;
  }
}

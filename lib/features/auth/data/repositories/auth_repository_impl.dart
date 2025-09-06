// AuthRepositoryImpl: الآن يتحقق صراحة من نجاح حفظ التوكن.
// إذا فشل حفظ التوكن نعيد Failure بدل إرجاع المستخدم كنجاح.
import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart' as failures;
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final TokenStorage tokenStorage;

  AuthRepositoryImpl({required this.remote, required this.tokenStorage});

  @override
  Future<Either<failures.Failure, Student>> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await remote.login(email, password);
      // تأكد من وجود التوكن قبل الحفظ
      if (res.token.isNotEmpty) {
        try {
          await tokenStorage.saveToken(res.token);
        } catch (e) {
          // فشل حفظ التوكن => اعتبر العملية فاشلة تزامنياً
          return Left(
            failures.ServerFailure('فشل في حفظ التوكن محليًا: ${e.toString()}'),
          );
        }
      } else {
        // توكن غير موجود في الاستجابة => فشل مصادقة أو خطأ في API
        return Left(
          failures.ServerFailure('توكن المصادقة مفقود من استجابة السيرفر'),
        );
      }
      return Right(res.user);
    } on AuthException catch (e) {
      return Left(failures.AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(failures.ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(failures.ServerFailure('خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<failures.Failure, Student>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final res = await remote.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );
      if (res.token.isNotEmpty) {
        try {
          await tokenStorage.saveToken(res.token);
        } catch (e) {
          return Left(
            failures.ServerFailure('فشل في حفظ التوكن محليًا: ${e.toString()}'),
          );
        }
      } else {
        return Left(
          failures.ServerFailure('توكن المصادقة مفقود من استجابة السيرفر'),
        );
      }
      return Right(res.user);
    } on AuthException catch (e) {
      return Left(failures.AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(failures.ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(failures.ServerFailure('خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<failures.Failure, Student?>> getProfile() async {
    try {
      final user = await remote.getProfile();
      return Right(user);
    } on AuthException catch (e) {
      return Left(failures.AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(failures.ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(failures.ServerFailure('خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<failures.Failure, Unit>> logout() async {
    try {
      // إن لم تخطر السيرفر فلا بأس: نمسح التوكن محليًا
      await tokenStorage.clear();
      return Right(unit);
    } on ServerException catch (e) {
      return Left(failures.ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(
        failures.ServerFailure('خطأ أثناء تسجيل الخروج: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<failures.Failure, bool>> hasValidSession() async {
    try {
      final t = await tokenStorage.readToken();
      final valid = t != null && t.isNotEmpty;
      return Right(valid);
    } catch (e) {
      return Left(
        failures.ServerFailure('خطأ في قراءة التوكن: ${e.toString()}'),
      );
    }
  }
}

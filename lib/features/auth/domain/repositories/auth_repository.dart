import 'package:dartz/dartz.dart';
import 'package:tfouki/core/error/failures.dart' as failures;
import '../entities/student.dart';

abstract class AuthRepository {
  Future<Either<failures.Failure, Student>> login({
    required String email,
    required String password,
  });

  Future<Either<failures.Failure, Student>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<Either<failures.Failure, Student?>> getProfile();

  Future<Either<failures.Failure, Unit>> logout();

  Future<Either<failures.Failure, bool>> hasValidSession();
}

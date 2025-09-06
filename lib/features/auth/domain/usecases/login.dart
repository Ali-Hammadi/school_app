import 'package:dartz/dartz.dart';
import 'package:tfouki/core/error/failures.dart' as failures;

import '../entities/student.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repo;
  LoginUseCase(this.repo);

  Future<Either<failures.Failure, Student>> call(
    String email,
    String password,
  ) {
    return repo.login(email: email, password: password);
  }
}

import 'package:dartz/dartz.dart';
import 'package:tfouki/core/error/failures.dart' as failures;

import '../entities/student.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repo;
  RegisterUseCase(this.repo);

  Future<Either<failures.Failure, Student>> call({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    return repo.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
  }
}

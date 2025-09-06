import 'package:dartz/dartz.dart';
import 'package:tfouki/core/error/failures.dart' as failures;

import '../repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repo;
  LogoutUseCase(this.repo);

  Future<Either<failures.Failure, Unit>> call() {
    return repo.logout();
  }
}

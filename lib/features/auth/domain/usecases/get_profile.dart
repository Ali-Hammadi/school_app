// lib/features/auth/domain/usecases/get_profile.dart

import 'package:dartz/dartz.dart';
import 'package:tfouki/core/error/failures.dart' as failures;

import '../entities/student.dart';
import '../repositories/auth_repository.dart';

class GetProfileUseCase {
  final AuthRepository repo;
  GetProfileUseCase(this.repo);

  Future<Either<failures.Failure, Student?>> call() {
    return repo.getProfile();
  }
}

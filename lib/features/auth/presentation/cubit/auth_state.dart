import 'package:equatable/equatable.dart';
import 'package:tfouki/features/auth/domain/entities/student.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

// الحساب مسجل في قاعدة البيانات
class AuthAuthenticated extends AuthState {
  final Student user;
  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

// الحساب لم يدخل بعد
class AuthUnauthenticated extends AuthState {}

//  الحساب غير مسجل في قاعدة البيانات
class UnRegisteredAccount extends AuthState {}

//
class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

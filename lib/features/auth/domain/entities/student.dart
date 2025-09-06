import 'package:equatable/equatable.dart';

class Student extends Equatable {
  final int id; // معرّف داخلي
  final String firstName; // الاسم
  final String lastName; // الكنية
  final String email; // فريد
  final bool isMathSubscribed; // مفعل أو لا
  final bool isPhysicsSubscribed; // مفعل أو لا
  final bool isChemistrySubscribed; // مفعل أو لا
  final bool isBiologySubscribed; // مفعل أو لا
  final bool isArabicSubscribed; // مفعل أو لا
  final bool isEnglishSubscribed; // مفعل أو لا
  final bool isIslamicSubscribed; // مفعل أو لا
  final bool isChristianSubscribed; // مفعل أو لا

  const Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.isMathSubscribed,
    required this.isPhysicsSubscribed,
    required this.isChemistrySubscribed,
    required this.isBiologySubscribed,
    required this.isArabicSubscribed,
    required this.isEnglishSubscribed,
    required this.isIslamicSubscribed,
    required this.isChristianSubscribed,
  });

  String get fullName => '$firstName $lastName';

  @override
  List<Object?> get props => [id, email];
}

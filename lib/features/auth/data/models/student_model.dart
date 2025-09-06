import '../../domain/entities/student.dart';

class StudentModel extends Student {
  const StudentModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.isMathSubscribed,
    required super.isPhysicsSubscribed,
    required super.isChemistrySubscribed,
    required super.isBiologySubscribed,
    required super.isArabicSubscribed,
    required super.isEnglishSubscribed,
    required super.isIslamicSubscribed,
    required super.isChristianSubscribed,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    // parsing resilient للـ id
    int parseId(dynamic v) {
      if (v == null) {
        return 0;
      }
      if (v is int) {
        return v;
      }
      if (v is String) {
        return int.tryParse(v) ?? 0;
      }
      if (v is double) {
        return v.toInt();
      }
      return 0;
    }

    return StudentModel(
      id: parseId(json['id']),
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      isMathSubscribed: json['is_math_subscribed'] as bool? ?? false,
      isPhysicsSubscribed: json['is_physics_subscribed'] as bool? ?? false,
      isChemistrySubscribed: json['is_chemistry_subscribed'] as bool? ?? false,
      isBiologySubscribed: json['is_biology_subscribed'] as bool? ?? false,
      isArabicSubscribed: json['is_arabic_subscribed'] as bool? ?? false,
      isEnglishSubscribed: json['is_english_subscribed'] as bool? ?? false,
      isIslamicSubscribed: json['is_islamic_subscribed'] as bool? ?? false,
      isChristianSubscribed: json['is_christian_subscribed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'is_math_subscribed': isMathSubscribed,
    'is_physics_subscribed': isPhysicsSubscribed,
    'is_chemistry_subscribed': isChemistrySubscribed,
    'is_biology_subscribed': isBiologySubscribed,
    'is_arabic_subscribed': isArabicSubscribed,
    'is_english_subscribed': isEnglishSubscribed,
    'is_islamic_subscribed': isIslamicSubscribed,
    'is_christian_subscribed': isChristianSubscribed,
  };
}

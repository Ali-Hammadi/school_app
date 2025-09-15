import 'package:flutter/material.dart';
import 'package:tfouki/features/auth/domain/entities/student.dart';

class Subject {
  final int id;
  final String name;
  final IconData icon;
  final bool Function(Student) isSubscribed;

  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.isSubscribed,
  });
}

final List<Subject> subjectsList = [
  Subject(
    id: 1,
    name: 'الرياضيات',
    icon: Icons.calculate,
    isSubscribed: (s) => s.isMathSubscribed,
  ),
  Subject(
    id: 2,
    name: 'الفيزياء',
    icon: Icons.bolt,
    isSubscribed: (s) => s.isPhysicsSubscribed,
  ),
  Subject(
    id: 3,
    name: 'الكيمياء',
    icon: Icons.science,
    isSubscribed: (s) => s.isChemistrySubscribed,
  ),
  Subject(
    id: 4,
    name: 'علم الأحياء',
    icon: Icons.biotech,
    isSubscribed: (s) => s.isBiologySubscribed,
  ),
  Subject(
    id: 5,
    name: 'اللغة العربية',
    icon: Icons.menu_book,
    isSubscribed: (s) => s.isArabicSubscribed,
  ),
  Subject(
    id: 6,
    name: 'English Series',
    icon: Icons.language,
    isSubscribed: (s) => s.isEnglishSubscribed,
  ),
  Subject(
    id: 7,
    name: 'Methode de Francais',
    icon: Icons.auto_stories,
    isSubscribed: (s) => s.isIslamicSubscribed,
  ),
  Subject(
    id: 7,
    name: 'Methode de Francais',
    icon: Icons.auto_stories,
    isSubscribed: (s) => s.isChristianSubscribed,
  ),
];

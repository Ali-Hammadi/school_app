import 'package:flutter/material.dart';

class Subject {
  final int id;
  final String name;
  final IconData icon;

  const Subject({required this.id, required this.name, required this.icon});
}

final List<Subject> subjectsList = [
  const Subject(id: 1, name: 'الرياضيات', icon: Icons.calculate),
  const Subject(id: 2, name: 'الفيزياء', icon: Icons.bolt),
  const Subject(id: 3, name: 'الكيمياء', icon: Icons.science),
  const Subject(id: 4, name: 'علم الأحياء', icon: Icons.biotech),
  const Subject(id: 5, name: 'اللغة العربية', icon: Icons.menu_book),
  const Subject(id: 6, name: 'English Series', icon: Icons.language),
  const Subject(id: 7, name: 'Methode de Francais', icon: Icons.auto_stories),
];

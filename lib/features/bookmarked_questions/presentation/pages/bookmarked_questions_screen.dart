import 'package:flutter/material.dart';

class StarredQuestionsScreen extends StatelessWidget {
  const StarredQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأسئلة المميزة')),
      body: const Center(child: Text('هنا تظهر الأسئلة المميزة')),
    );
  }
}

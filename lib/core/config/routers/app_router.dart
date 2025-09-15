import 'package:flutter/material.dart';
import 'package:tfouki/features/auth/domain/entities/student.dart';

import 'package:tfouki/features/auth/presentation/pages/login_screen.dart';
import 'package:tfouki/features/auth/presentation/pages/register_screen.dart';
import 'package:tfouki/features/bookmarked_questions/presentation/pages/bookmarked_questions_screen.dart';
import 'package:tfouki/features/home/presentation/pages/home_screen.dart';
import 'package:tfouki/features/notes/presentation/pages/notes_screen.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/RegisterScreen':
        return MaterialPageRoute(builder: (_) => RegisterScreen());
      case '/LoginScreen':
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case '/home':
        final student = settings.arguments as Student;
        return MaterialPageRoute(builder: (_) => HomeScreen(student: student));

      case '/notes':
        return MaterialPageRoute(builder: (_) => NotesScreen());
      case '/starred_questions':
        return MaterialPageRoute(builder: (_) => StarredQuestionsScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/core/config/themes/theme_cubit/theme_cubit.dart';
import 'package:tfouki/features/auth/domain/entities/student.dart';
import 'package:tfouki/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:tfouki/features/home/data/models/subjects.dart';
import 'package:tfouki/features/home/presentation/widgets/subject_card.dart';
import 'package:tfouki/features/lessons/presentation/pages/lessons_screen.dart';

class HomeScreen extends StatelessWidget {
  final Student student;
  final List<Subject> subjects = subjectsList;
  HomeScreen({super.key, required this.student});

  static const double _padding = 12.0;
  static const int _crossAxisCount = 2;
  static const double _childAspectRatio = 3 / 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      endDrawer: _buildEndDrawer(context),
      body: _buildSubjectsGrid(context),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      leading: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          final isDarkMode = state.themeData.brightness == Brightness.dark;
          return IconButton(
            icon: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          );
        },
      ),
      title: const Text('تفوقي'),
      actions: [
        Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            );
          },
        ),
      ],
    );
  }

  // 3. بناء واجهة القائمة الجانبية في دالة منفصلة
  Widget _buildEndDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // يمكنك إضافة رأس للقائمة هنا مثل DrawerHeader إذا أردت
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            child: Image.asset('assets/images/app_logo/logo_without_bg.png'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('تسجيل الخروج'),
            onTap: () async {
              // أولاً: إغلاق القائمة الجانبية
              Navigator.pop(context);

              // ثانياً: تنفيذ عملية تسجيل الخروج
              await context.read<AuthCubit>().logout();

              // ثالثاً: الانتقال إلى شاشة تسجيل الدخول
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/LoginScreen');
              }
            },
          ),
          // يمكنك إضافة عناصر أخرى هنا، مثل "الإعدادات" أو "عن التطبيق"
        ],
      ),
    );
  }

  Widget _buildSubjectsGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(_padding),
      child: GridView.builder(
        itemCount: subjects.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _crossAxisCount,
          crossAxisSpacing: _padding,
          mainAxisSpacing: _padding,
          childAspectRatio: _childAspectRatio,
        ),
        itemBuilder: (context, index) {
          final subject = subjects[index];
          final isAllowed = subject.isSubscribed(student);

          return SubjectCard(
            subjectName: subject.name,
            icon: subject.icon,
            onTap: () {
              if (isAllowed) {
                _navigateToLessons(context, subject);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('لم يتم تفعيل اشتراكك في ${subject.name}'),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  void _navigateToLessons(BuildContext context, Subject subject) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) =>
            LessonsScreen(subjectId: subject.id, subjectName: subject.name),
        transitionsBuilder: (_, animation, _, child) {
          final scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          );
          return ScaleTransition(scale: scaleAnimation, child: child);
        },
      ),
    );
  }
}

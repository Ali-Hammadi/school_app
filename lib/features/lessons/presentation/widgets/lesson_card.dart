import 'package:flutter/material.dart';

import 'package:tfouki/core/utils/consts/app_consts.dart';

class LessonCard extends StatelessWidget {
  final String name;
  final int score;
  final VoidCallback onTap;

  const LessonCard({
    super.key,
    required this.name,
    required this.score,
    required this.onTap,
  });

  Color getScoreColor(BuildContext context) {
    if (score == 100) {
      return Colors.green;
    } else if (score >= 60) {
      return Colors.amber;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        borderRadius: BorderRadius.circular(AppConsts.radius),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          '$score%',
          style: TextStyle(
            color: getScoreColor(context),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

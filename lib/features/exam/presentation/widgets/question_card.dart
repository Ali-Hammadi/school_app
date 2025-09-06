import 'package:flutter/material.dart';
import 'package:tfouki/features/exam/domain/entities/question.dart';

class QuestionCard extends StatelessWidget {
  final Question question;
  final String? selectedAnswer;
  final bool isFinished;
  final void Function(String optionKey) onSelectAnswer;
  final Future<void> Function(bool newValue) onToggleStar;
  final bool isSaving;

  const QuestionCard({
    super.key,
    required this.question,
    required this.selectedAnswer,
    required this.isFinished,
    required this.onSelectAnswer,
    required this.onToggleStar,
    required this.isSaving,
  });

  @override
  Widget build(BuildContext context) {
    Color? getTileColor(String optionKey) {
      if (!isFinished) return null;

      if (question.correctOption == optionKey) {
        return Colors.green.withAlpha(75);
      }
      if (selectedAnswer == optionKey && question.correctOption != optionKey) {
        return Colors.red.withAlpha(75);
      }
      return null;
    }

    Widget buildOption(String optionKey, String? optionText) {
      if (optionText == null || optionText.isEmpty) {
        return const SizedBox.shrink();
      }

      // داخل RadioGroup لا نمرّر groupValue/onChanged هنا (ستُدارّ المجموعة من RadioGroup)
      return RadioListTile<String>(
        value: optionKey,
        title: Text('$optionKey) $optionText'),
        // نضع selected ليتصرف الـ ListTile كمتسق مع اختيار الـ radio
        selected: selectedAnswer == optionKey,
        tileColor: getTileColor(optionKey),
        // نترك onChanged و groupValue فارغين — RadioGroup سيهتمّ بالتفاعلات
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question.imagePath != null &&
                    question.imagePath!.isNotEmpty)
                  // حماية من خطأ تحميل الصورة
                  Image.asset(
                    question.imagePath!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 180,
                    errorBuilder: (ctx, error, stack) => SizedBox(
                      height: 180,
                      child: Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 48,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  question.questionText,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),

                // هنا نلفّ خيارات السؤال داخل RadioGroup ليُدارّ groupValue و onChanged مركزياً
                // ملاحظة: RadioGroup.onChanged مطلوب لذلك نمرِّر دالة تقوم بالتحقّق من isFinished قبل التغيير
                RadioGroup<String>(
                  groupValue: selectedAnswer,
                  onChanged: (val) {
                    // val قد تكون null وفق التوقيع؛ نتجاهل nulls ونمنع التغيير لو انتهى الامتحان
                    if (val == null) return;
                    if (isFinished) return;
                    onSelectAnswer(val);
                  },
                  child: Column(
                    children: [
                      buildOption('a', question.optionA),
                      buildOption('b', question.optionB),
                      buildOption('c', question.optionC),
                      buildOption('d', question.optionD),
                    ],
                  ),
                ),

                if (question.explanation != null &&
                    question.explanation!.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.blue),
                      tooltip: 'عرض التفسير',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('التفسير'),
                            content: Text(question.explanation!),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('إغلاق'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
              ],
            ),
          ),
          Positioned(
            top: 4,
            left: 4,
            child: isSaving
                ? const SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : IconButton(
                    icon: Icon(
                      question.starred ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () async {
                      // ننفّذ الانتظار هنا حتى يتعامل الـ Cubit مع الحفظ والـ rollback
                      await onToggleStar(!question.starred);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

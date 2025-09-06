import 'package:tfouki/features/exam/domain/entities/question.dart';

class QuestionModel extends Question {
  QuestionModel({
    required super.id,
    required super.lessonId,
    required super.questionText,
    required super.optionA,
    required super.optionB,
    super.optionC,
    super.optionD,
    required super.correctOption,
    super.imagePath,
    super.explanation,
    required super.starred,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    String parseString(dynamic v) => v?.toString() ?? '';

    return QuestionModel(
      id: parseInt(map['id']),
      lessonId: parseInt(map['lesson_id']),
      questionText: parseString(map['question_text']),
      // لأنّ الـ domain يتطلب optionA و optionB non-null، نعطي fallback ''
      optionA: parseString(map['option_a']),
      optionB: parseString(map['option_b']),
      optionC: map['option_c']?.toString(),
      optionD: map['option_d']?.toString(),
      correctOption: parseString(map['correct_option']),
      imagePath: map['image_path']?.toString(),
      explanation: map['explanation']?.toString(),
      // تحويل من 0/1 إلى bool
      starred: (map['starred'] ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'question_text': questionText,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'correct_option': correctOption,
      'image_path': imagePath,
      'explanation': explanation,
      'starred': starred ? 1 : 0,
    };
  }
}

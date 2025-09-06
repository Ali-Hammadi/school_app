class Question {
  final int id;
  final int lessonId;
  final String questionText;
  final String optionA;
  final String optionB;
  final String? optionC;
  final String? optionD;
  final String correctOption;
  final String? imagePath;
  final String? explanation;
  final bool starred;

  Question({
    required this.id,
    required this.lessonId,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    this.optionC,
    this.optionD,
    required this.correctOption,
    this.imagePath,
    this.explanation,
    required this.starred,
  });

  /// copyWith لتسهيل إنشاء نسخة معدّلة من الكيان (مهم عند عمل optimistic updates)
  Question copyWith({
    int? id,
    int? lessonId,
    String? questionText,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    String? correctOption,
    String? imagePath,
    String? explanation,
    bool? starred,
  }) {
    return Question(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      questionText: questionText ?? this.questionText,
      optionA: optionA ?? this.optionA,
      optionB: optionB ?? this.optionB,
      optionC: optionC ?? this.optionC,
      optionD: optionD ?? this.optionD,
      correctOption: correctOption ?? this.correctOption,
      imagePath: imagePath ?? this.imagePath,
      explanation: explanation ?? this.explanation,
      starred: starred ?? this.starred,
    );
  }
}

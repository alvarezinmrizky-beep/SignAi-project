class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.answerClassId,
    required this.explanation,
    required this.imageAsset,
    this.options = const [],
  });

  final String id;
  final String prompt;
  final int answerClassId;
  final String explanation;
  final String imageAsset;

  final List<int> options;

  QuizQuestion copyWith({
    List<int>? options,
  }) {
    return QuizQuestion(
      id: id,
      prompt: prompt,
      answerClassId: answerClassId,
      explanation: explanation,
      imageAsset: imageAsset,
      options: options ?? this.options,
    );
  }

  factory QuizQuestion.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    final answerId =
        (map['answerClassId'] as num).toInt();

    return QuizQuestion(
      id: id,
      prompt: map['prompt'] as String? ?? '',
      answerClassId: answerId,
      explanation: map['explanation'] as String? ?? '',
      imageAsset: map['imageAsset'] as String? ??
          'assets/signs/class_${answerId.toString().padLeft(2, '0')}.png',
    );
  }
}
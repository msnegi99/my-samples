class Quiz {
  final String title;
  final String description;
  final List<Question> questions;

  const Quiz({
    required this.title,
    required this.description,
    required this.questions,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      title: json['title'] as String? ?? 'Quiz',
      description: json['description'] as String? ?? '',
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((item) => Question.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Question {
  final int id;
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;

  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final options = List<String>.from(json['options'] as List<dynamic>);
    final answer = json['answer'] as int;

    if (options.isEmpty || answer < 0 || answer >= options.length) {
      throw FormatException('Invalid options or answer index for question ${json['id']}');
    }

    return Question(
      id: json['id'] as int,
      question: json['question'] as String,
      options: options,
      answer: answer,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

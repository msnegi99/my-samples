class QuizQuestion {
  final String id;
  final String type;
  final String question;
  final String? mediaUrl;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.type,
    required this.question,
    required this.mediaUrl,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final options = (json['options'] as List).map((e) => e.toString()).toList();
    final answer = (json['answerIndex'] as num).toInt();
    if (options.isEmpty || answer < 0 || answer >= options.length) {
      throw FormatException('Invalid options or answerIndex for ${json['id']}');
    }
    final type = (json['type'] ?? 'text').toString().toLowerCase();
    if (!['text', 'image', 'audio', 'video'].contains(type)) {
      throw FormatException('Unsupported question type: $type');
    }
    return QuizQuestion(
      id: json['id'].toString(),
      type: type,
      question: json['question'].toString(),
      mediaUrl: json['mediaUrl']?.toString(),
      options: options,
      answerIndex: answer,
      explanation: (json['explanation'] ?? '').toString(),
    );
  }
}

class QuizData {
  final String title;
  final String description;
  final List<QuizQuestion> questions;

  const QuizData({
    required this.title,
    required this.description,
    required this.questions,
  });

  factory QuizData.fromJson(Map<String, dynamic> json) => QuizData(
        title: (json['title'] ?? 'Quiz').toString(),
        description: (json['description'] ?? '').toString(),
        questions: (json['questions'] as List)
            .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

import 'package:flutter/material.dart';
import '../models/quiz_model.dart';

class QuizScreen extends StatefulWidget {
  final Quiz quiz;

  const QuizScreen({super.key, required this.quiz});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  int? selectedAnswer;
  bool isAnswered = false;

  Question get question => widget.quiz.questions[currentQuestion];

  void selectAnswer(int index) {
    if (isAnswered) return;
    setState(() {
      selectedAnswer = index;
      isAnswered = true;
      if (index == question.answer) score++;
    });
  }

  void nextQuestion() {
    if (currentQuestion < widget.quiz.questions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = null;
        isAnswered = false;
      });
    } else {
      showResult();
    }
  }

  void showResult() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quiz Completed!'),
        content: Text('Your score: $score / ${widget.quiz.questions.length}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              setState(() {
                currentQuestion = 0;
                score = 0;
                selectedAnswer = null;
                isAnswered = false;
              });
            },
            child: const Text('Restart Quiz'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Color optionColor(int index) {
    if (!isAnswered) return Theme.of(context).colorScheme.surface;
    if (index == question.answer) return Colors.green.shade100;
    if (index == selectedAnswer) return Colors.red.shade100;
    return Theme.of(context).colorScheme.surface;
  }

  @override
  Widget build(BuildContext context) {
    final progress = (currentQuestion + 1) / widget.quiz.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question ${currentQuestion + 1} of ${widget.quiz.questions.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress, minHeight: 8),
              const SizedBox(height: 28),
              Text(question.question, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              ...List.generate(question.options.length, (index) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: optionColor(index),
                      padding: const EdgeInsets.all(16),
                      alignment: Alignment.centerLeft,
                      side: BorderSide(
                        color: isAnswered && index == question.answer
                            ? Colors.green
                            : Colors.grey.shade400,
                      ),
                    ),
                    onPressed: () => selectAnswer(index),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            question.options[index],
                            style: const TextStyle(color: Colors.black87, fontSize: 16),
                          ),
                        ),
                        if (isAnswered && index == question.answer)
                          const Icon(Icons.check_circle, color: Colors.green),
                        if (isAnswered && index == selectedAnswer && index != question.answer)
                          const Icon(Icons.cancel, color: Colors.red),
                      ],
                    ),
                  ),
                );
              }),
              if (isAnswered && question.explanation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  question.explanation,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.blueGrey.shade700,
                      ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isAnswered ? nextQuestion : null,
                  child: Text(
                    currentQuestion == widget.quiz.questions.length - 1
                        ? 'Finish Quiz'
                        : 'Next Question',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

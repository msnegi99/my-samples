import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/quiz_model.dart';
import 'screens/quiz_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<Quiz> loadQuiz() async {
    final jsonString = await rootBundle.loadString('assets/quiz.json');
    final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
    return Quiz.fromJson(jsonData);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dynamic Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: FutureBuilder<Quiz>(
        future: loadQuiz(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Error loading quiz: ${snapshot.error}'),
                ),
              ),
            );
          }
          final quiz = snapshot.data;
          if (quiz == null || quiz.questions.isEmpty) {
            return const Scaffold(
              body: Center(child: Text('No questions available')),
            );
          }
          return QuizScreen(quiz: quiz);
        },
      ),
    );
  }
}

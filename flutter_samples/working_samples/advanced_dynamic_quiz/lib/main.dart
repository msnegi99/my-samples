import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/quiz_question.dart';
import 'screens/quiz_screen.dart';

void main() => runApp(const MultimediaQuizApp());

class MultimediaQuizApp extends StatelessWidget {
  const MultimediaQuizApp({super.key});

  Future<QuizData> _loadQuiz() async {
    final raw = await rootBundle.loadString('assets/quiz.json');
    return QuizData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Multimedia Quiz',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3659C9)),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: FutureBuilder<QuizData>(
        future: _loadQuiz(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load quiz data: ${snapshot.error}'),
              )),
            );
          }
          return QuizScreen(quiz: snapshot.data!);
        },
      ),
    );
  }
}

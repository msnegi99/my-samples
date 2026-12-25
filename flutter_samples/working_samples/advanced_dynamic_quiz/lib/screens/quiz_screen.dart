import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import '../widgets/audio_question_player.dart';
import '../widgets/video_question_player.dart';

class QuizScreen extends StatefulWidget {
  final QuizData quiz;
  const QuizScreen({super.key, required this.quiz});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _selected;
  int _score = 0;
  bool _answered = false;

  QuizQuestion get _question => widget.quiz.questions[_index];
  bool get _finished => _index >= widget.quiz.questions.length;

  void _checkAnswer() {
    if (_selected == null || _answered) return;
    setState(() {
      _answered = true;
      if (_selected == _question.answerIndex) _score++;
    });
  }

  void _next() {
    if (_index == widget.quiz.questions.length - 1) {
      setState(() => _index++);
    } else {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selected = null;
      _score = 0;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.quiz.questions.isEmpty) {
      return const Scaffold(body: Center(child: Text('No questions found in quiz.json.')));
    }
    if (_finished) return _resultView();

    final q = _question;
    final progress = (_index + 1) / widget.quiz.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text('${_index + 1}/${widget.quiz.questions.length}')),
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: progress, minHeight: 6),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Text(widget.quiz.description, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 18),
                  Text(q.question, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 18),
                  _mediaView(q),
                  const SizedBox(height: 18),
                  ...List.generate(q.options.length, (i) => _optionTile(q, i)),
                  if (_answered) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _selected == q.answerIndex
                            ? Colors.green.withValues(alpha: .10)
                            : Colors.red.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_selected == q.answerIndex ? 'Correct answer!' : 'Not quite',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(q.explanation),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _answered ? _next : (_selected == null ? null : _checkAnswer),
                  child: Text(_answered
                      ? (_index == widget.quiz.questions.length - 1 ? 'View results' : 'Next question')
                      : 'Check answer'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mediaView(QuizQuestion q) {
    final url = q.mediaUrl;
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    switch (q.type) {
      case 'image':
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            url,
            height: 230,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _MediaError(label: 'Image could not be loaded'),
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
          ),
        );
      case 'audio':
        return AudioQuestionPlayer(key: ValueKey(q.id), url: url);
      case 'video':
        return VideoQuestionPlayer(key: ValueKey(q.id), url: url);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _optionTile(QuizQuestion q, int i) {
    final selected = _selected == i;
    final correct = _answered && i == q.answerIndex;
    final wrong = _answered && selected && i != q.answerIndex;
    final color = correct ? Colors.green : (wrong ? Colors.red : null);
    return Card(
      color: color?.withValues(alpha: .10),
      child: RadioListTile<int>(
        value: i,
        groupValue: _selected,
        onChanged: _answered ? null : (value) => setState(() => _selected = value),
        title: Text(q.options[i]),
        secondary: correct
            ? const Icon(Icons.check_circle, color: Colors.green)
            : wrong
                ? const Icon(Icons.cancel, color: Colors.red)
                : null,
      ),
    );
  }

  Widget _resultView() {
    final total = widget.quiz.questions.length;
    final percent = total == 0 ? 0 : (_score / total * 100).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz results')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 76, color: Colors.amber),
              const SizedBox(height: 16),
              Text('You scored $_score out of $total',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('$percent% correct'),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _restart,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaError extends StatelessWidget {
  final String label;
  const _MediaError({required this.label});

  @override
  Widget build(BuildContext context) => Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label),
      );
}

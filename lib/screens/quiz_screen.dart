import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../providers/quiz_provider.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String title;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.title,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _correct = 0;
  int? _selectedIndex;
  bool _finished = false;

  Question get _question => widget.questions[_index];

  void _selectAnswer(int index) {
    if (_selectedIndex != null) return;
    setState(() {
      _selectedIndex = index;
      if (index == _question.correctIndex) _correct++;
    });
  }

  Future<void> _nextQuestion() async {
    if (_index + 1 < widget.questions.length) {
      setState(() {
        _index++;
        _selectedIndex = null;
      });
      return;
    }
    if (_finished) return;
    _finished = true;
    await context.read<QuizProvider>().addResult(
          correct: _correct,
          total: widget.questions.length,
        );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          correct: _correct,
          total: widget.questions.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('لا توجد أسئلة متاحة في هذا القسم.')),
      );
    }

    final question = _question;
    final answered = _selectedIndex != null;
    final progress = (_index + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('السؤال ${_index + 1} من ${widget.questions.length}'),
                Text('${(progress * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 24),
            Text(
              question.text,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            ...List.generate(question.options.length, (index) {
              final isCorrect = index == question.correctIndex;
              final isSelected = index == _selectedIndex;
              Color? background;
              if (answered && isCorrect) {
                background = Colors.green.withOpacity(0.14);
              } else if (answered && isSelected && !isCorrect) {
                background = Colors.red.withOpacity(0.12);
              }
              return Card(
                color: background,
                child: ListTile(
                  onTap: answered ? null : () => _selectAnswer(index),
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(question.options[index]),
                  trailing: answered && isCorrect
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : answered && isSelected
                          ? const Icon(Icons.cancel, color: Colors.red)
                          : null,
                ),
              );
            }),
            if (answered) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedIndex == question.correctIndex
                            ? 'إجابة صحيحة'
                            : 'إجابة غير صحيحة',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _selectedIndex == question.correctIndex
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(question.explanation),
                      if (question.source != null && question.source!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'المصدر: ${question.source}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _nextQuestion,
                child: Text(
                  _index + 1 == widget.questions.length
                      ? 'عرض النتيجة'
                      : 'السؤال التالي',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

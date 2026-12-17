import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/quiz_provider.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _startQuiz(
    BuildContext context,
    Future<List<dynamic>> questionsFuture,
    String title,
  ) async {
    final questions = await questionsFuture;
    if (!context.mounted || questions.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          questions: questions.cast(),
          title: title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();
    final categories = provider.categories.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('رياحين'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: provider.loadCategories,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(label: 'النقاط', value: provider.totalPoints),
                    _StatItem(label: 'مجاب', value: provider.totalAnswered),
                    _StatItem(label: 'صحيح', value: provider.totalCorrect),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _startQuiz(
                context,
                provider.loadRandom(limit: 10),
                'تحدي عشوائي',
              ),
              icon: const Icon(Icons.shuffle),
              label: const Text('تحدي عشوائي (10 أسئلة)'),
            ),
            const SizedBox(height: 24),
            Text(
              'اختر مجال المسابقة',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (categories.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              ...categories.map(
                (entry) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.menu_book),
                    ),
                    title: Text(entry.key),
                    subtitle: Text('${entry.value} أسئلة'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => _startQuiz(
                      context,
                      provider.loadByCategory(entry.key, limit: 10),
                      entry.key,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        Text(label),
      ],
    );
  }
}

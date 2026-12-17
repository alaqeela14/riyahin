import '../models/question.dart';
import 'seed_questions.dart';

// Browser preview store; native platforms continue using SQLite.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  final List<Question> _questions = List<Question>.from(seedQuestions);

  Future<List<Question>> getByCategory(String category, {int limit = 10}) async {
    final items = _questions.where((q) => q.category == category).toList()..shuffle();
    return items.take(limit).toList();
  }

  Future<Map<String, int>> getCategoriesCount() async {
    final result = <String, int>{};
    for (final question in _questions) {
      result[question.category] = (result[question.category] ?? 0) + 1;
    }
    return result;
  }

  Future<List<Question>> getRandom({int limit = 10}) async {
    final items = List<Question>.from(_questions)..shuffle();
    return items.take(limit).toList();
  }

  Future<int> insert(Question question) async {
    final nextId = _questions.length + 1;
    _questions.add(Question(
      id: nextId,
      category: question.category,
      subcategory: question.subcategory,
      difficulty: question.difficulty,
      ageGroup: question.ageGroup,
      type: question.type,
      text: question.text,
      options: question.options,
      correctIndex: question.correctIndex,
      explanation: question.explanation,
      source: question.source,
    ));
    return nextId;
  }
}

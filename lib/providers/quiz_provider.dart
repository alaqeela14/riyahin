import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';
import '../models/question.dart';

class QuizProvider extends ChangeNotifier {
  int totalPoints = 0;
  int totalAnswered = 0;
  int totalCorrect = 0;
  Map<String, int> categories = {};

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    totalPoints = prefs.getInt('totalPoints') ?? 0;
    totalAnswered = prefs.getInt('totalAnswered') ?? 0;
    totalCorrect = prefs.getInt('totalCorrect') ?? 0;
    notifyListeners();
    await loadCategories();
  }

  Future<void> addResult({required int correct, required int total}) async {
    totalPoints += correct * 10;
    totalAnswered += total;
    totalCorrect += correct;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('totalPoints', totalPoints);
    await prefs.setInt('totalAnswered', totalAnswered);
    await prefs.setInt('totalCorrect', totalCorrect);
    notifyListeners();
  }

  Future<List<Question>> loadByCategory(String category, {int limit = 10}) {
    return DatabaseHelper.instance.getByCategory(category, limit: limit);
  }

  Future<List<Question>> loadRandom({int limit = 10}) {
    return DatabaseHelper.instance.getRandom(limit: limit);
  }

  Future<void> loadCategories() async {
    categories = await DatabaseHelper.instance.getCategoriesCount();
    notifyListeners();
  }
}

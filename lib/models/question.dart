class Question {
  final int? id;
  final String category;
  final String? subcategory;
  final String difficulty;
  final String ageGroup;
  final String type;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? source;

  const Question({
    this.id,
    required this.category,
    this.subcategory,
    this.difficulty = 'easy',
    this.ageGroup = 'all',
    this.type = 'mcq',
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.source,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'subcategory': subcategory,
        'difficulty': difficulty,
        'ageGroup': ageGroup,
        'type': type,
        'text': text,
        'options': options.join('||'),
        'correctIndex': correctIndex,
        'explanation': explanation,
        'source': source,
      };

  factory Question.fromMap(Map<String, dynamic> map) {
    final rawOptions = (map['options'] as String?) ?? '';
    return Question(
      id: map['id'] as int?,
      category: map['category'] as String,
      subcategory: map['subcategory'] as String?,
      difficulty: (map['difficulty'] as String?) ?? 'easy',
      ageGroup: (map['ageGroup'] as String?) ?? 'all',
      type: (map['type'] as String?) ?? 'mcq',
      text: map['text'] as String,
      options: rawOptions.isEmpty ? <String>[] : rawOptions.split('||'),
      correctIndex: (map['correctIndex'] as int?) ?? 0,
      explanation: (map['explanation'] as String?) ?? '',
      source: map['source'] as String?,
    );
  }
}

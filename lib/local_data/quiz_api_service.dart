import 'quiz_categories.dart';
import 'quiz_questions.dart';

class QuizApiService {
  const QuizApiService();

  /// GET /categories
  Future<List<Map<String, Object>>> getCategories() async =>
      QuizCategories.data;

  /// GET /questions/{category_id}. Unknown categories return an empty list.
  Future<List<Map<String, Object>>> getQuestions(String categoryId) async =>
      QuizQuestions.data[categoryId] ?? const [];
}

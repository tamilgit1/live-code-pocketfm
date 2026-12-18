import 'question.dart';

abstract interface class QuestionsRepository {
  Future<List<Question>> getQuestions(String categoryId);
}

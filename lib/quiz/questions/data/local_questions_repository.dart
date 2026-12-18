import '../../../local_data/quiz_api_service.dart';
import '../domain/question.dart';
import '../domain/questions_repository.dart';

class LocalQuestionsRepository implements QuestionsRepository {
  const LocalQuestionsRepository(this._apiService);

  final QuizApiService _apiService;

  @override
  Future<List<Question>> getQuestions(String categoryId) async {
    final questions = await _apiService.getQuestions(categoryId);
    return List.unmodifiable(questions.map(Question.fromJson));
  }
}

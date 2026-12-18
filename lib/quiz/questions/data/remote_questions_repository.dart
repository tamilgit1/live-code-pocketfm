import '../../../remote_data/remote_quiz_api_service.dart';
import '../domain/question.dart';
import '../domain/questions_repository.dart';

class RemoteQuestionsRepository implements QuestionsRepository {
  const RemoteQuestionsRepository(this._apiService);

  final RemoteQuizApiService _apiService;

  @override
  Future<List<Question>> getQuestions(String categoryId) async {
    final questions = await _apiService.getQuestions(categoryId);
    return List.unmodifiable(questions.map(Question.fromJson));
  }
}

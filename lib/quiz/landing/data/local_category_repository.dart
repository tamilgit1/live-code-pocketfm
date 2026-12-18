import '../../../local_data/quiz_api_service.dart';
import '../domain/category.dart';
import '../domain/category_repository.dart';

class LocalCategoryRepository implements CategoryRepository {
  const LocalCategoryRepository(this._apiService);

  final QuizApiService _apiService;

  @override
  Future<List<Category>> getCategories() async {
    final categories = await _apiService.getCategories();
    return List.unmodifiable(categories.map(Category.fromJson));
  }
}

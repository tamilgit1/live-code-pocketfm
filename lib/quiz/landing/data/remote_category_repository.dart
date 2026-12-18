import '../../../remote_data/remote_quiz_api_service.dart';
import '../domain/category.dart';
import '../domain/category_repository.dart';

class RemoteCategoryRepository implements CategoryRepository {
  const RemoteCategoryRepository(this._apiService);

  final RemoteQuizApiService _apiService;

  @override
  Future<List<Category>> getCategories() async {
    final categories = await _apiService.getCategories();
    return List.unmodifiable(categories.map(Category.fromJson));
  }
}

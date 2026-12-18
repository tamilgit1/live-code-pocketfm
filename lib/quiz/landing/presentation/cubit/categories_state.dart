import '../../domain/category.dart';

sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded(this.categories);

  final List<Category> categories;
}

final class CategoriesError extends CategoriesState {
  const CategoriesError();
}

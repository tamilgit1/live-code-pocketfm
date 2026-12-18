import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/category_repository.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesLoading());

  final CategoryRepository _repository;

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    try {
      final categories = await _repository.getCategories();
      if (!isClosed) {
        emit(CategoriesLoaded(categories));
      }
    } catch (_) {
      if (!isClosed) emit(const CategoriesError());
    }
  }
}

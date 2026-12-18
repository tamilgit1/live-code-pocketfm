import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_layout.dart';
import '../../../core/constants/app_strings.dart';
import '../../questions/domain/questions_repository.dart';
import '../../questions/presentation/bloc/questions_bloc.dart';
import '../../questions/presentation/bloc/questions_event.dart';
import '../../questions/presentation/questions_screen.dart';
import 'cubit/categories_cubit.dart';
import 'cubit/categories_state.dart';
import 'widgets/category_card.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (context, state) => switch (state) {
            CategoriesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            CategoriesError() => Center(
              child: FilledButton(
                onPressed: () =>
                    context.read<CategoriesCubit>().loadCategories(),
                child: const Text(AppStrings.retryCategories),
              ),
            ),
            CategoriesLoaded(categories: []) => const Center(
              child: Text(AppStrings.noCategories),
            ),
            CategoriesLoaded(:final categories) => GridView.builder(
              padding: AppLayout.pagePadding,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: AppLayout.categoryWidth,
                mainAxisExtent: AppLayout.categoryHeight,
                crossAxisSpacing: AppLayout.gridSpacing,
                mainAxisSpacing: AppLayout.gridSpacing,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return CategoryCard(
                  category: category,
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (context) => BlocProvider(
                          create: (context) =>
                              QuestionsBloc(context.read<QuestionsRepository>())
                                ..add(GetQuestions(category.id)),
                          child: QuestionsScreen(
                            categoryId: category.id,
                            categoryName: category.name,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          },
        ),
      ),
    );
  }
}

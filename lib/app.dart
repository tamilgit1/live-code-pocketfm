import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'quiz/landing/domain/category_repository.dart';
import 'quiz/landing/presentation/cubit/categories_cubit.dart';

import 'core/constants/app_strings.dart';
import 'quiz/landing/presentation/landing_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.light,
      home: BlocProvider(
        create: (context) =>
            CategoriesCubit(context.read<CategoryRepository>())
              ..loadCategories(),
        child: const LandingScreen(),
      ),
    );
  }
}

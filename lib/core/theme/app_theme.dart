import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final light = _build(ColorScheme.fromSeed(seedColor: AppColors.seed));

  static ThemeData _build(ColorScheme colors) => ThemeData(
    colorScheme: colors,
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(),
    ),
    listTileTheme: ListTileThemeData(
      selectedTileColor: colors.primaryContainer,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      linearMinHeight: 8,
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
  );
}

extension QuizStyles on ThemeData {
  TextStyle? get categoryTitle => textTheme.titleMedium?.copyWith(
    color: AppColors.categoryForeground,
    fontWeight: FontWeight.w600,
  );

  RoundedRectangleBorder answerShape({required bool selected}) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      );
}

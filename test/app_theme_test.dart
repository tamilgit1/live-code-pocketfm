import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:live_code/main.dart';
import 'package:live_code/app.dart';
import 'package:live_code/quiz/landing/presentation/widgets/category_card.dart';

void main() {
  testWidgets(
    'Quiz uses shared component themes and preserves category colors',
    (tester) async {
      await tester.pumpWidget(
        const QuizDependencies(source: 'local', child: MyApp()),
      );
      await tester.pumpAndSettle();
      final geography = find.text('Geography');
      final theme = Theme.of(tester.element(geography));
      expect(theme.cardTheme.margin, EdgeInsets.zero);
      expect(theme.inputDecorationTheme.border, isA<OutlineInputBorder>());
      expect(
        theme.listTileTheme.selectedTileColor,
        theme.colorScheme.primaryContainer,
      );
      expect(theme.progressIndicatorTheme.linearMinHeight, 8);
      expect(
        theme.progressIndicatorTheme.borderRadius,
        BorderRadius.circular(8),
      );
      final category = tester
          .widget<CategoryCard>(find.byType(CategoryCard).first)
          .category;
      expect(
        tester.widget<Card>(find.byType(Card).first).color,
        Color(category.colorArgb),
      );
      expect(
        tester.widget<Text>(geography).style?.color,
        const Color(0xFF202839),
      );
    },
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:live_code/quiz/questions/presentation/widgets/choice_inputs.dart';
import 'package:live_code/quiz/questions/presentation/widgets/text_answer_input.dart';

void main() {
  testWidgets('Single choice reports the selected index', (tester) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChoiceInput(
            options: const ['A', 'B'],
            selected: 0,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    expect(selected, 1);
  });
  testWidgets('Multiple choice emits a new set without mutating its input', (
    tester,
  ) async {
    final original = {0};
    Set<int>? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultipleChoiceInput(
            options: const ['A', 'B'],
            selected: original,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    expect(original, {0});
    expect(selected, {0, 1});
  });
  testWidgets('Text input restores its draft and reports edits', (
    tester,
  ) async {
    String? draft;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TextAnswerInput(
            initialValue: 'saved',
            multiline: true,
            onChanged: (value) => draft = value,
          ),
        ),
      ),
    );
    expect(find.text('saved'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'new draft');
    expect(draft, 'new draft');
  });
}

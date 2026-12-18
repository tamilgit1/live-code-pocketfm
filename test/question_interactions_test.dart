import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:live_code/app.dart';
import 'package:live_code/main.dart';
import 'package:live_code/local_data/quiz_categories.dart';
import 'package:live_code/local_data/quiz_questions.dart';
import 'package:live_code/quiz/questions/domain/question.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_bloc.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_state.dart';
import 'package:live_code/quiz/questions/presentation/questions_screen.dart';

void main() {
  test('Each category has valid questions, unique IDs and valid answers', () {
    final ids = QuizCategories.data.map((c) => c['id']).toSet();
    expect(ids, hasLength(QuizCategories.data.length));
    expect(QuizQuestions.data.keys.toSet(), ids);
    for (final rows in QuizQuestions.data.values) {
      expect(rows, isNotEmpty);
      expect(rows.map((row) => row['id']).toSet(), hasLength(rows.length));
      for (final row in rows) {
        final q = Question.fromJson(row);
        expect(q.id.trim(), isNotEmpty);
        expect(q.text.trim(), isNotEmpty);
        expect(q.accepts(q.correctAnswer), isTrue);
        if (q.correctAnswer is WrittenAnswer) {
          expect(q.options, isEmpty);
          continue;
        }
        final options = q.options.map((s) => s.trim().toLowerCase()).toSet();
        expect(options, hasLength(4), reason: q.id);
        expect(options, isNot(contains('')));
      }
    }
  });
  for (final category in QuizCategories.data) {
    final id = category['id'] as String;
    testWidgets(
      '$id: options, controls, progress, results and return to categories',
      (tester) async {
        final questions = QuizQuestions.data[id]!
            .map(Question.fromJson)
            .toList();
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          const QuizDependencies(source: 'local', child: MyApp()),
        );
        await tester.pumpAndSettle();
        final title = find.text(category['name'] as String);
        await tester.ensureVisible(title);
        await tester.tap(title);
        await tester.pumpAndSettle();
        final bloc = tester
            .element(find.byType(QuestionsScreen))
            .read<QuestionsBloc>();
        bool enabled(String label) => tester
            .widget<ButtonStyleButton>(
              find.ancestor(
                of: find.text(label),
                matching: find.bySubtype<ButtonStyleButton>(),
              ),
            )
            .enabled;
        final tiles = find.byType(RadioListTile<int>);
        for (final (i, q) in questions.indexed) {
          final last = i == questions.length - 1;
          final action = last ? 'Submit' : 'Next';
          void check(Answer? selection) {
            final state = bloc.state as QuestionsInProgress;
            final count = i + (selection == null ? 0 : 1);
            expect(state.currentIndex, i);
            final actual = state.answers[q.id];
            if (selection == null) {
              expect(actual, isNull);
            } else if (selection is SingleChoice) {
              expect((actual as SingleChoice).index, selection.index);
            } else {
              expect(q.isCorrect(actual), isTrue);
            }
            expect(state.answeredCount, count);
            expect(
              find.text('Question ${i + 1} of ${questions.length}'),
              findsOneWidget,
            );
            expect(find.text(q.text), findsOneWidget);
            expect(
              find.text(
                '$count answered · ${(count / questions.length * 100).round()}%',
              ),
              findsOneWidget,
            );
            expect(
              tester
                  .widget<LinearProgressIndicator>(
                    find.byType(LinearProgressIndicator),
                  )
                  .value,
              closeTo(count / questions.length, 1e-9),
            );
            expect(enabled('Previous'), i > 0);
            expect(enabled(action), selection != null);
            expect(find.text(last ? 'Next' : 'Submit'), findsNothing);
            if (q.correctAnswer is WrittenAnswer) {
              expect(find.byType(TextField), findsOneWidget);
              return;
            }
            if (q.correctAnswer is MultipleChoices) {
              expect(find.byType(CheckboxListTile), findsNWidgets(4));
              return;
            }
            expect(tiles, findsNWidgets(4));
            for (var j = 0; j < 4; j++) {
              final tile = tester.widget<RadioListTile<int>>(tiles.at(j));
              expect((tile.title as Text).data, q.options[j]);
              expect(tile.selected, j == (selection as SingleChoice?)?.index);
            }
          }

          check(null);
          switch (q.correctAnswer) {
            case SingleChoice(:final index):
              for (final choice in [
                0,
                1,
                2,
                3,
              ].where((n) => n != index).followedBy([index])) {
                await tester.ensureVisible(tiles.at(choice));
                await tester.pumpAndSettle();
                await tester.tap(tiles.at(choice));
                await tester.pumpAndSettle();
                check(SingleChoice(choice));
              }
            case WrittenAnswer(:final text):
              await tester.enterText(find.byType(TextField), text);
              await tester.pumpAndSettle();
              check(q.correctAnswer);
            case MultipleChoices(:final indices):
              for (final index in indices) {
                final tile = find.byType(CheckboxListTile).at(index);
                await tester.ensureVisible(tile);
                await tester.pumpAndSettle();
                await tester.tap(tile);
                await tester.pumpAndSettle();
              }
              check(q.correctAnswer);
          }
          await tester.tap(find.text(action));
          await tester.pump();
          await tester.pump();
          if (!last) {
            expect(enabled('Previous'), isFalse);
          } else {
            expect(
              find.bySemanticsLabel('Preparing your result'),
              findsOneWidget,
            );
          }
          await tester.pumpAndSettle();
        }
        expect(find.text('Outstanding'), findsOneWidget);
        expect(find.text('100.0%'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(title, findsOneWidget);
        expect(bloc.isClosed, isTrue);
      },
    );
  }
}

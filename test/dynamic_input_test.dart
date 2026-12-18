import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:live_code/quiz/questions/domain/question.dart';
import 'package:live_code/quiz/questions/data/remote_questions_repository.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_bloc.dart';
import 'package:live_code/quiz/questions/presentation/questions_screen.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_event.dart';
import 'package:live_code/remote_data/remote_quiz_api_service.dart';

const rows = [
  {
    'id': 'a',
    'question': 'Capital of Japan?',
    'inputType': 'oneliner',
    'answer': 'Tokyo',
    'keywords': ['Tokyo'],
  },
  {
    'id': 'b',
    'question': 'Select even numbers',
    'inputType': 'mult_selection',
    'options': ['1', '2', '3', '4'],
    'answer': [1, 3],
  },
  {
    'id': 'c',
    'question': 'Write two words',
    'inputType': 'textBox',
    'answer': 'Hello world',
  },
];
void main() {
  test('Written keywords require whole words and phrases in any order', () {
    for (final type in ['textBox', 'oneliner']) {
      final q = Question.fromJson({
        'id': 'x',
        'question': 'Where?',
        'inputType': type,
        'answer': 'Seine in northern France',
        'keywords': ['Seine', 'northern France'],
      });
      expect(
        q.isCorrect(
          const WrittenAnswer('In Northern   FRANCE, the Seine flows.'),
        ),
        isTrue,
      );
      expect(q.isCorrect(const WrittenAnswer('Seine')), isFalse);
      expect(
        q.isCorrect(const WrittenAnswer('Seines in northern France')),
        isFalse,
      );
      expect(
        q.isCorrect(const WrittenAnswer('Seine in northern parts of France')),
        isFalse,
      );
    }
  });
  test(
    'Checkbox keywords resolve to exact selections regardless of label order',
    () {
      final q = Question.fromJson(
        {
          ...rows[1],
          'options': ['East Asia', 'Eurasia', 'Western Europe', 'Japan'],
          'keywords': ['EUROPE', 'asia'],
        }..remove('answer'),
      );
      expect(q.isCorrect(MultipleChoices([2, 0])), isTrue);
      expect(q.isCorrect(MultipleChoices([2, 1])), isFalse);
      expect(q.isCorrect(MultipleChoices([2])), isFalse);
      expect(q.isCorrect(MultipleChoices([0, 1, 2])), isFalse);
    },
  );
  test('Bad keyword configurations fail during parsing', () {
    for (final keywords in [
      [],
      [' '],
      ['???'],
      ['missing'],
      [1],
      ['2'],
    ]) {
      expect(
        () => Question.fromJson({...rows[1], 'keywords': keywords}),
        throwsFormatException,
      );
    }
  });

  test('Multi-selection requires the exact set and text ignores case and whitespace', () {
    final multi = Question.fromJson(rows[1]);
    expect(multi.isCorrect(MultipleChoices([3, 1])), isTrue);
    expect(multi.isCorrect(MultipleChoices([1])), isFalse);
    expect(multi.isCorrect(MultipleChoices([0, 1, 3])), isFalse);
    final text = Question.fromJson(rows[2]);
    expect(text.isCorrect(const WrittenAnswer(' Hello   WORLD ')), isTrue);
    expect(text.isCorrect(const WrittenAnswer('Hello')), isFalse);
  });
  test('Invalid answer keys and unknown types are rejected', () {
    for (final row in [
      {...rows[0], 'answer': '  '},
      {...rows[0], 'inputType': 'unknown'},
      {
        ...rows[1],
        'answer': [0, 0],
      },
      {
        ...rows[1],
        'answer': [4],
      },
      {...rows[1], 'answer': []},
    ]) {
      expect(() => Question.fromJson(row), throwsFormatException);
    }
  });
  test('Legacy JSON defaults to single selection', () {
    final q = Question.fromJson({
      'id': 'old',
      'question': 'Choose',
      'options': ['a', 'b', 'c', 'd'],
      'answer': 2,
    });
    expect(q.inputType, InputType.singleSelection);
    expect(q.isCorrect(const SingleChoice(2)), isTrue);
  });

  testWidgets('Mixed remote quiz supports clearing, review and exact scoring', (
    tester,
  ) async {
    final api = RemoteQuizApiService(
      MockClient((_) async => http.Response(jsonEncode(rows), 200)),
      'https://test.invalid',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) =>
              QuestionsBloc(RemoteQuestionsRepository(api))
                ..add(const GetQuestions('demo')),
          child: const QuestionsScreen(
            categoryId: 'demo',
            categoryName: 'Demo',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    final field = find.byType(TextField);
    Future<void> type(String value) async {
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
    }

    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).maxLines, 1);
    await type('   ');
    await tap('Next');
    expect(field, findsOneWidget);
    await type(' Tokyo ');
    await tap('Next');
    expect(find.byType(CheckboxListTile), findsNWidgets(4));
    await tap('4');
    await tap('4');
    await tap('Next');
    expect(find.text('1 answered · 33%'), findsOneWidget);
    await tap('4');
    await tap('2');
    await tap('Previous');
    expect(tester.widget<TextField>(field).controller!.text, ' Tokyo ');
    await type('');
    await tap('Next');
    expect(field, findsOneWidget);
    await type('The capital is TOKYO.');
    await tap('Next');
    for (final label in ['2', '4']) {
      expect(
        tester
            .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, label),
            )
            .value,
        isTrue,
      );
    }
    await tap('Next');
    expect(tester.widget<TextField>(field).maxLines, greaterThan(1));
    await type('hello\nworld');
    await type('');
    await tap('Submit');
    expect(field, findsOneWidget);
    await type('hello\nworld');
    await tap('Submit');
    expect(find.text('100.0%'), findsOneWidget);
  });
}

import 'package:live_code/quiz/questions/domain/question.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:live_code/app.dart';
import 'package:live_code/main.dart';
import 'package:live_code/local_data/quiz_questions.dart';
import 'package:live_code/quiz/landing/data/remote_category_repository.dart';
import 'package:live_code/quiz/questions/data/remote_questions_repository.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_bloc.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_event.dart';
import 'package:live_code/quiz/questions/presentation/questions_screen.dart';
import 'package:live_code/quiz/result/presentation/result_screen.dart';
import 'package:live_code/remote_data/mock_quiz_client.dart';
import 'package:live_code/remote_data/remote_quiz_api_service.dart';

void main() {
  test('Mock routes decode categories, questions and empty lists', () async {
    final client = mockQuizClient(delay: Duration.zero);
    addTearDown(client.close);
    final api = RemoteQuizApiService(client, 'https://quiz.invalid');
    final categories = await RemoteCategoryRepository(api).getCategories();
    final repo = RemoteQuestionsRepository(api);
    expect(categories.first.id, 'geography');
    expect(
      ((await repo.getQuestions('geography')).first.correctAnswer
              as SingleChoice)
          .index,
      1,
    );
    expect(await repo.getQuestions('missing'), isEmpty);
  });
  test(
    'Remote requests preserve base path and reject invalid responses',
    () async {
      for (final response in [
        http.Response('[]', 503),
        http.Response('{', 200),
        http.Response('{}', 200),
        http.Response('[{"id":"a"},{"id":"a"}]', 200),
      ]) {
        final api = RemoteQuizApiService(
          MockClient((request) async {
            expect(
              request.url.toString(),
              'https://example.org/v1/questions/a%2Fb',
            );
            return response;
          }),
          'https://example.org/v1/',
        );
        await expectLater(api.getQuestions('a/b'), throwsA(isA<Exception>()));
      }
    },
  );
  test('Network and timeout failures propagate', () async {
    for (final client in [
      MockClient((_) async => throw http.ClientException('offline')),
      MockClient((_) => Completer<http.Response>().future),
    ]) {
      final api = RemoteQuizApiService(
        client,
        'https://example.org',
        timeout: const Duration(milliseconds: 5),
      );
      await expectLater(
        api.getCategories(),
        throwsA(anyOf(isA<http.ClientException>(), isA<TimeoutException>())),
      );
    }
  });
  testWidgets('Default app opens a category', (tester) async {
    await tester.pumpWidget(const QuizDependencies(child: MyApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Geography'));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsOneWidget);
  });

  Future<void> openQuiz(
    WidgetTester tester,
    int count, {
    bool failFirst = false,
  }) async {
    final api = RemoteQuizApiService(
      MockClient((_) async {
        if (failFirst) {
          failFirst = false;
          return http.Response('', 500);
        }
        return http.Response(
          jsonEncode(QuizQuestions.data['geography']!.take(count).toList()),
          200,
        );
      }),
      'https://quiz.invalid',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) =>
              QuestionsBloc(RemoteQuestionsRepository(api))
                ..add(const GetQuestions('geography')),
          child: const QuestionsScreen(
            categoryId: 'geography',
            categoryName: 'Geography',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'No skipping, review retains progress and editing affects score',
    (tester) async {
      await openQuiz(tester, 2);
      await tap(tester, 'Previous');
      await tap(tester, 'Next');
      tester
          .element(find.byType(QuestionsScreen))
          .read<QuestionsBloc>()
          .add(const NextQuestion());
      await tester.drag(find.byType(PageView), const Offset(-700, 0));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 2'), findsOneWidget);
      await tap(tester, 'Kyoto');
      await tap(tester, 'Next');
      await tap(tester, 'Submit');
      await tap(tester, 'Previous');
      expect(
        tester
            .widget<RadioListTile<int>>(
              find.widgetWithText(RadioListTile<int>, 'Kyoto'),
            )
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.5,
      );
      await tap(tester, 'Tokyo');
      expect(find.text('1 answered · 50%'), findsOneWidget);
      await tap(tester, 'Next');
      await tap(tester, 'Pacific Ocean');
      expect(find.text('2 answered · 100%'), findsOneWidget);
      await tap(tester, 'Submit');
      expect(
        tester
            .widget<ResultScreen>(find.byType(ResultScreen))
            .result
            .correctAnswers,
        2,
      );
    },
  );
  testWidgets('Retry a failed single question quiz', (tester) async {
    await openQuiz(tester, 1, failFirst: true);
    await tap(tester, 'Could not load questions. Retry');
    await tap(tester, 'Tokyo');
    await tap(tester, 'Submit');
    expect(find.text('Quiz Result'), findsOneWidget);
  });
  testWidgets('Empty quiz', (tester) async {
    await openQuiz(tester, 0);
    expect(find.text('No questions available.'), findsOneWidget);
  });
}

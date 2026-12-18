import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:live_code/quiz/questions/domain/question.dart';
import 'package:live_code/quiz/questions/domain/questions_repository.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_bloc.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_state.dart';
import 'package:live_code/quiz/questions/presentation/bloc/questions_event.dart';
import 'package:live_code/quiz/questions/presentation/questions_screen.dart';
import 'package:live_code/quiz/result/domain/result_model.dart';

class _Repository implements QuestionsRepository {
  final request = Completer<List<Question>>();
  @override
  Future<List<Question>> getQuestions(String categoryId) => request.future;
}

const questions = [
  Question(
    id: 'a',
    text: 'A?',
    options: ['a', 'b', 'c', 'd'],
    correctAnswer: SingleChoice(0),
  ),
  Question(
    id: 'b',
    text: 'B?',
    options: ['a', 'b', 'c', 'd'],
    correctAnswer: SingleChoice(1),
  ),
];

void main() {
  testWidgets('Loading and failure expose no answers or navigation controls', (
    tester,
  ) async {
    final repo = _Repository();
    final bloc = QuestionsBloc(repo);
    addTearDown(bloc.close);
    bloc.add(const GetQuestions('test'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const QuestionsScreen(
            categoryId: 'test',
            categoryName: 'Test',
          ),
        ),
      ),
    );
    expect(bloc.state, isA<QuestionsLoading>());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    repo.request.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(bloc.state, isA<QuestionsError>());
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Could not load questions. Retry'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.text('Next'), findsNothing);
    expect(find.text('Submit'), findsNothing);
  });

  test('Only valid changes emit states, review preserves answers and submission runs once', () async {
    final repo = _Repository();
    final bloc = QuestionsBloc(repo);
    addTearDown(bloc.close);
    final emitted = <QuestionsState>[];
    final sub = bloc.stream.listen(emitted.add);
    addTearDown(sub.cancel);
    Future<void> send(QuestionsEvent event) async {
      bloc.add(event);
      await Future<void>.delayed(Duration.zero);
    }

    Future<void> ignored(List<QuestionsEvent> events) async {
      final before = emitted.length;
      for (final event in events) {
        await send(event);
        expect(
          emitted,
          hasLength(before),
          reason: event.runtimeType.toString(),
        );
      }
    }

    await send(const GetQuestions('test'));
    await ignored(const [
      AnswerUpdated('a', SingleChoice(1)),
      NextQuestion(),
      PreviousQuestion(),
      Submit(),
    ]);
    final loaded = bloc.stream.first;
    repo.request.complete(questions);
    expect(await loaded, isA<QuestionsInProgress>());
    await ignored(const [
      PreviousQuestion(),
      NextQuestion(),
      Submit(),
      AnswerUpdated('missing', SingleChoice(0)),
      AnswerUpdated('a', SingleChoice(-1)),
      AnswerUpdated('a', SingleChoice(4)),
    ]);
    await send(const AnswerUpdated('a', SingleChoice(0)));
    final first = bloc.state as QuestionsInProgress;
    expect(first.progress, 0.5);
    await ignored(const [AnswerUpdated('a', SingleChoice(0)), Submit()]);
    await send(const NextQuestion());
    await ignored(const [NextQuestion(), Submit()]);
    await send(const AnswerUpdated('b', SingleChoice(1)));
    await send(const PreviousQuestion());
    expect((bloc.state as QuestionsInProgress).progress, 1);
    await ignored(const [Submit()]);
    await send(const AnswerUpdated('a', SingleChoice(3)));
    expect((first.answers['a'] as SingleChoice).index, 0);
    await send(const NextQuestion());
    await send(const Submit());
    expect(emitted[emitted.length - 2], isA<FetchingResult>());
    final score = (bloc.state as ResultReady).result;
    expect(score.correctAnswers, 1);
    expect(score.wrongAnswers, 1);
    expect(score.percentage, 50);
    expect(score.grade, ResultGrade.pass);
    await ignored(const [
      Submit(),
      PreviousQuestion(),
      NextQuestion(),
      GetQuestions('test'),
      AnswerUpdated('a', SingleChoice(1)),
    ]);
    expect(emitted.whereType<ResultReady>(), hasLength(1));
  });

  test('Score grade changes at 40 and 80 percent', () {
    for (final (correct, grade) in [
      (0, ResultGrade.fail),
      (39, ResultGrade.fail),
      (40, ResultGrade.pass),
      (79, ResultGrade.pass),
      (80, ResultGrade.outstanding),
      (100, ResultGrade.outstanding),
    ]) {
      expect(
        ResultModel.fromScore(
          totalQuestions: 100,
          correctAnswers: correct,
        ).grade,
        grade,
      );
    }
  });
}

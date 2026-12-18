import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:live_code/main.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_code/app.dart';
import 'package:live_code/quiz/landing/domain/category.dart';
import 'package:live_code/quiz/landing/domain/category_repository.dart';
import 'package:live_code/quiz/questions/domain/question.dart';
import 'package:live_code/quiz/questions/domain/questions_repository.dart';

class _Categories implements CategoryRepository {
  int attempts = 0;
  @override
  Future<List<Category>> getCategories() async {
    if (++attempts == 1) throw Exception('offline');
    return const [
      Category(
        id: 'math',
        name: 'Arithmetic',
        colorArgb: 0xffeeeeee,
        imageUrl: 'https://example.invalid/math.png',
      ),
    ];
  }
}

class _Questions implements QuestionsRepository {
  String? requestedId;
  @override
  Future<List<Question>> getQuestions(String categoryId) async {
    requestedId = categoryId;
    return const [
      Question(
        id: 'sum',
        text: 'Two plus two?',
        options: ['1', '2', '3', '4'],
        correctAnswer: SingleChoice(3),
      ),
    ];
  }
}

class _Client extends http.BaseClient {
  final paths = <String>[];
  int closes = 0;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    return http.StreamedResponse(Stream.value('[]'.codeUnits), 200);
  }

  @override
  void close() {
    closes++;
  }
}

void main() {
  testWidgets(
    'Each app owns an isolated GetIt container with lazy repositories',
    (tester) async {
      Future<GetIt> mount() async {
        await tester.pumpWidget(
          QuizDependencies(
            key: UniqueKey(),
            source: 'local',
            child: const SizedBox(),
          ),
        );
        final context = tester.element(find.byType(SizedBox));
        final di = context.read<GetIt>();
        expect(di.isRegistered<http.Client>(), isFalse);
        expect(
          di<CategoryRepository>(),
          same(context.read<CategoryRepository>()),
        );
        expect(
          di<QuestionsRepository>(),
          same(context.read<QuestionsRepository>()),
        );
        return di;
      }

      final first = await mount();
      final second = await mount();
      expect(first, isNot(same(second)));
      await tester.pumpAndSettle();
      expect(first.isRegistered<CategoryRepository>(), isFalse);
    },
  );

  testWidgets('Remote repositories share one client until disposal', (
    tester,
  ) async {
    final client = _Client();
    int creations = 0;
    late CategoryRepository categories;
    late QuestionsRepository questions;
    await tester.pumpWidget(
      QuizDependencies(
        source: 'remote',
        baseUrl: 'https://example.org/api',
        clientFactory: () {
          creations++;
          return client;
        },
        child: Builder(
          builder: (context) {
            categories = context.read<CategoryRepository>();
            questions = context.read<QuestionsRepository>();
            return const SizedBox();
          },
        ),
      ),
    );
    await categories.getCategories();
    await questions.getQuestions('math');
    expect(creations, 1);
    expect(client.paths, ['/api/categories', '/api/questions/math']);
    expect(client.closes, 0);
    await tester.pumpWidget(const SizedBox());
    expect(client.closes, 1);
  });

  testWidgets(
    'Injected repositories handle category retry and question navigation',
    (tester) async {
      final categories = _Categories();
      final questions = _Questions();
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<CategoryRepository>.value(value: categories),
            RepositoryProvider<QuestionsRepository>.value(value: questions),
          ],
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(categories.attempts, 1);
      await tester.tap(find.text('Could not load categories. Retry'));
      await tester.pumpAndSettle();
      expect(categories.attempts, 2);
      await tester.tap(find.text('Arithmetic'));
      await tester.pumpAndSettle();
      expect(questions.requestedId, 'math');
      expect(find.text('Two plus two?'), findsOneWidget);
    },
  );
}

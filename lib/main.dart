import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'di/dependencies.dart';
import 'quiz/landing/domain/category_repository.dart';

import 'core/constants/app_config.dart';
import 'quiz/questions/domain/questions_repository.dart';

void main() => runApp(const QuizDependencies(child: MyApp()));

class QuizDependencies extends StatelessWidget {
  const QuizDependencies({
    required this.child,
    super.key,
    this.source = AppConfig.source,
    this.baseUrl = AppConfig.baseUrl,
    this.clientFactory,
  });
  final Widget child;
  final String source;
  final String baseUrl;
  final http.Client Function()? clientFactory;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<GetIt>(
          create: (_) => createDependencies(
            source: source,
            baseUrl: baseUrl,
            clientFactory: clientFactory,
          ),
          dispose: (di) => unawaited(di.reset()),
        ),
        RepositoryProvider<CategoryRepository>(
          create: (context) => context.read<GetIt>().get<CategoryRepository>(),
        ),
        RepositoryProvider<QuestionsRepository>(
          create: (context) => context.read<GetIt>().get<QuestionsRepository>(),
        ),
      ],
      child: child,
    );
  }
}

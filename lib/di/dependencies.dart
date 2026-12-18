import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../core/constants/app_config.dart';
import '../local_data/quiz_api_service.dart';
import '../quiz/landing/data/local_category_repository.dart';
import '../quiz/landing/data/remote_category_repository.dart';
import '../quiz/landing/domain/category_repository.dart';
import '../quiz/questions/data/local_questions_repository.dart';
import '../quiz/questions/data/remote_questions_repository.dart';
import '../quiz/questions/domain/questions_repository.dart';
import '../remote_data/mock_quiz_client.dart';
import '../remote_data/remote_quiz_api_service.dart';

GetIt createDependencies({
  required String source,
  required String baseUrl,
  http.Client Function()? clientFactory,
}) {
  final di = GetIt.asNewInstance();
  if (source == AppConfig.local) {
    di.registerSingleton<QuizApiService>(const QuizApiService());
    di.registerLazySingleton<CategoryRepository>(
      () => LocalCategoryRepository(di<QuizApiService>()),
    );
    di.registerLazySingleton<QuestionsRepository>(
      () => LocalQuestionsRepository(di<QuizApiService>()),
    );
    return di;
  }
  if (source != AppConfig.mock && source != AppConfig.remote) {
    throw ArgumentError.value(source, AppConfig.sourceKey);
  }
  di.registerLazySingleton<http.Client>(
    () => source == AppConfig.mock
        ? mockQuizClient()
        : clientFactory?.call() ?? http.Client(),
    dispose: (client) => client.close(),
  );
  di.registerLazySingleton<RemoteQuizApiService>(
    () => RemoteQuizApiService(
      di<http.Client>(),
      source == AppConfig.mock ? AppConfig.mockBaseUrl : baseUrl,
    ),
  );
  di.registerLazySingleton<CategoryRepository>(
    () => RemoteCategoryRepository(di<RemoteQuizApiService>()),
  );
  di.registerLazySingleton<QuestionsRepository>(
    () => RemoteQuestionsRepository(di<RemoteQuizApiService>()),
  );
  return di;
}

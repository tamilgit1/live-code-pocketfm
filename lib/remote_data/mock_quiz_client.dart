import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../core/constants/api_constants.dart';
import '../local_data/quiz_api_service.dart';

http.Client mockQuizClient({Duration delay = ApiConstants.mockDelay}) {
  const api = QuizApiService();
  return MockClient((request) async {
    await Future<void>.delayed(delay);
    final data = switch (request.url.pathSegments) {
      [ApiConstants.categories] => await api.getCategories(),
      [ApiConstants.questions, final id] => await api.getQuestions(id),
      _ => null,
    };
    return http.Response.bytes(
      utf8.encode(jsonEncode(data)),
      data == null ? 404 : 200,
      headers: ApiConstants.responseHeaders,
    );
  });
}

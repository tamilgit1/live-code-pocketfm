import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../core/constants/quiz_fields.dart';
import '../core/constants/validation_messages.dart';

class RemoteQuizApiService {
  const RemoteQuizApiService(
    this.client,
    this.baseUrl, {
    this.timeout = ApiConstants.timeout,
  });
  final http.Client client;
  final String baseUrl;
  final Duration timeout;

  Future<List<Map<String, Object?>>> getCategories() =>
      _get([ApiConstants.categories]);
  Future<List<Map<String, Object?>>> getQuestions(String id) =>
      _get([ApiConstants.questions, id]);

  Future<List<Map<String, Object?>>> _get(List<String> path) async {
    final base = Uri.parse(baseUrl);
    if (!ApiConstants.schemes.contains(base.scheme) || base.host.isEmpty) {
      throw const FormatException(ValidationMessages.invalidUrl);
    }
    final uri = base.replace(
      pathSegments: [...base.pathSegments.where((s) => s.isNotEmpty), ...path],
    );
    final response = await client
        .get(uri, headers: ApiConstants.requestHeaders)
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        ApiConstants.httpError(response.statusCode),
        uri,
      );
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! List) {
      throw const FormatException(ValidationMessages.expectedArray);
    }
    final ids = <String>{};
    return data.map((row) {
      if (row is! Map<String, dynamic> ||
          row[QuizFields.id] is! String ||
          (row[QuizFields.id] as String).trim().isEmpty ||
          !ids.add(row[QuizFields.id])) {
        throw const FormatException(ValidationMessages.uniqueIds);
      }
      return row;
    }).toList();
  }
}

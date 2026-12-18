abstract final class ApiConstants {
  static const categories = 'categories';
  static const questions = 'questions';
  static const json = 'application/json';
  static const accept = 'Accept';
  static const contentType = 'content-type';

  static const timeout = Duration(seconds: 10);
  static const mockDelay = Duration(milliseconds: 500);
  static const schemes = {'http', 'https'};
  static const requestHeaders = {accept: json};
  static const responseHeaders = {contentType: json};
  static String httpError(int statusCode) => 'HTTP $statusCode';
}

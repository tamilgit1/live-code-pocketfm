abstract final class AppStrings {
  static const appTitle = 'Quiz App';
  static const resultTitle = 'Quiz Result';
  static const retryCategories = 'Could not load categories. Retry';
  static const noCategories = 'No categories available.';
  static const retryQuestions = 'Could not load questions. Retry';
  static const noQuestions = 'No questions available.';
  static const preparingResult = 'Preparing your result';
  static const questionsAnswered = 'Questions answered';
  static const selectAll = 'Select all that apply';
  static const yourAnswer = 'Your answer';
  static const previous = 'Previous';
  static const next = 'Next';
  static const submit = 'Submit';
  static const fail = 'Fail';
  static const passLabel = 'Pass';
  static const outstanding = 'Outstanding';
  static const totalQuestions = 'Total questions';
  static const correctAnswers = 'Correct answers';
  static const wrongAnswers = 'Wrong answers';
  static const percentage = 'Percentage';
  static const grade = 'Grade';

  static String questionPosition(int current, int total) =>
      'Question $current of $total';
  static String answeredProgress(int count, double progress) =>
      '$count answered · ${(progress * 100).round()}%';
  static String scorePercentage(double percentage) =>
      '${percentage.toStringAsFixed(1)}%';
}

import '../../../result/domain/result_model.dart';
import '../../domain/question.dart';

sealed class QuestionsState {
  const QuestionsState();
}

final class QuestionsLoading extends QuestionsState {
  const QuestionsLoading();
}

final class QuestionsError extends QuestionsState {
  const QuestionsError();
}

final class QuestionsInProgress extends QuestionsState {
  const QuestionsInProgress(
    this.questions, [
    this.answers = const {},
    this.currentIndex = 0,
  ]);
  final List<Question> questions;
  final Map<String, Answer> answers;
  final int currentIndex;

  int get answeredCount => answers.length;
  double get progress =>
      questions.isEmpty ? 0 : answeredCount / questions.length;
  bool get isFirstQuestion => currentIndex == 0;
  bool get isLastQuestion => currentIndex == questions.length - 1;
  bool get canGoPrevious => !isFirstQuestion;
  bool get canGoNext =>
      questions.isNotEmpty &&
      !isLastQuestion &&
      answers.containsKey(questions[currentIndex].id);
  bool get canSubmit =>
      questions.isNotEmpty && questions.every((q) => answers.containsKey(q.id));
  QuestionsInProgress move(int delta) =>
      QuestionsInProgress(questions, answers, currentIndex + delta);
}

final class FetchingResult extends QuestionsState {
  const FetchingResult();
}

final class ResultReady extends QuestionsState {
  const ResultReady(this.result);
  final ResultModel result;
}

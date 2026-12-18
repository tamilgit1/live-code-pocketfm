import '../../domain/question.dart';

sealed class QuestionsEvent {
  const QuestionsEvent();
}

final class GetQuestions extends QuestionsEvent {
  const GetQuestions(this.categoryId);

  final String categoryId;
}

final class AnswerUpdated extends QuestionsEvent {
  const AnswerUpdated(this.questionId, this.answer);
  final String questionId;
  final Answer answer;
}

final class Submit extends QuestionsEvent {
  const Submit();
}

final class NextQuestion extends QuestionsEvent {
  const NextQuestion();
}

final class PreviousQuestion extends QuestionsEvent {
  const PreviousQuestion();
}

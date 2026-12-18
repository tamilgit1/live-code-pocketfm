import 'package:bloc/bloc.dart';

import '../../../result/domain/result_model.dart';
import '../../domain/question.dart';
import '../../domain/questions_repository.dart';
import 'questions_event.dart';
import 'questions_state.dart';

class QuestionsBloc extends Bloc<QuestionsEvent, QuestionsState> {
  QuestionsBloc(this._repository) : super(const QuestionsLoading()) {
    on<GetQuestions>(_getQuestions);
    on<AnswerUpdated>(_updateAnswer);
    on<NextQuestion>(_nextQuestion);
    on<PreviousQuestion>(_previousQuestion);
    on<Submit>(_submit);
  }

  final QuestionsRepository _repository;

  Future<void> _getQuestions(
    GetQuestions event,
    Emitter<QuestionsState> emit,
  ) async {
    if (state is FetchingResult || state is ResultReady) return;
    emit(const QuestionsLoading());
    try {
      final questions = await _repository.getQuestions(event.categoryId);
      if (!emit.isDone) {
        emit(QuestionsInProgress(questions));
      }
    } catch (_) {
      if (!emit.isDone) emit(const QuestionsError());
    }
  }

  void _updateAnswer(AnswerUpdated event, Emitter<QuestionsState> emit) {
    final current = state;
    if (current is! QuestionsInProgress) return;

    if (current.questions.isEmpty) return;
    final question = current.questions[current.currentIndex];
    final answer = event.answer;
    if (question.id != event.questionId || !question.accepts(answer)) return;
    final previous = current.answers[question.id];
    final empty = switch (answer) {
      WrittenAnswer(:final text) => text.trim().isEmpty,
      MultipleChoices(:final indices) => indices.isEmpty,
      SingleChoice() => false,
    };
    if (empty && previous == null ||
        previous is SingleChoice &&
            answer is SingleChoice &&
            previous.index == answer.index) {
      return;
    }
    final answers = Map.of(current.answers);
    if (empty) {
      answers.remove(question.id);
    } else {
      answers[question.id] = answer;
    }
    emit(
      QuestionsInProgress(
        current.questions,
        Map.unmodifiable(answers),
        current.currentIndex,
      ),
    );
  }

  void _nextQuestion(NextQuestion event, Emitter<QuestionsState> emit) {
    final current = state;
    if (current is QuestionsInProgress && current.canGoNext) {
      emit(current.move(1));
    }
  }

  void _previousQuestion(PreviousQuestion event, Emitter<QuestionsState> emit) {
    final current = state;
    if (current is QuestionsInProgress && current.canGoPrevious) {
      emit(current.move(-1));
    }
  }

  void _submit(Submit event, Emitter<QuestionsState> emit) {
    final current = state;
    if (current is! QuestionsInProgress ||
        !current.isLastQuestion ||
        !current.canSubmit) {
      return;
    }

    emit(const FetchingResult());
    final total = current.questions.length;
    final correct = current.questions
        .where((question) => question.isCorrect(current.answers[question.id]))
        .length;
    emit(
      ResultReady(
        ResultModel.fromScore(totalQuestions: total, correctAnswers: correct),
      ),
    );
  }
}

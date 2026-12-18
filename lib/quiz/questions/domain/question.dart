import '../../../core/constants/quiz_fields.dart';
import '../../../core/constants/validation_messages.dart';

enum InputType { singleSelection, multiSelection, oneliner, textBox }

sealed class Answer {
  const Answer();
}

final class SingleChoice extends Answer {
  const SingleChoice(this.index);
  final int index;
}

final class MultipleChoices extends Answer {
  MultipleChoices(Iterable<int> values) : indices = Set.unmodifiable(values);
  final Set<int> indices;
}

final class WrittenAnswer extends Answer {
  static final _spaces = RegExp(r'\s+');
  const WrittenAnswer(this.text);
  final String text;
  String get normalized => text.trim().toLowerCase().replaceAll(_spaces, ' ');
}

class Question {
  static final _separators = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

  static String _words(String text) =>
      text.toLowerCase().replaceAll(_separators, ' ').trim();

  static bool _containsPhrase(String text, String phrase) =>
      ' ${_words(text)} '.contains(' $phrase ');

  static List<String> _parseKeywords(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List ||
        raw.isEmpty ||
        raw.any((k) => k is! String || _words(k).isEmpty)) {
      throw const FormatException(ValidationMessages.keywords);
    }
    return List.unmodifiable(raw.cast<String>().map(_words).toSet());
  }

  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswer,
    this.keywords = const [],
    this.inputType = InputType.singleSelection,
  });
  final String id;
  final String text;
  final List<String> options;
  final InputType inputType;
  final Answer correctAnswer;
  final List<String> keywords;

  factory Question.fromJson(Map<String, Object?> json) {
    final id = json[QuizFields.id] as String;
    final text = json[QuizFields.question] as String;
    final answer = json[QuizFields.answer];
    final keywords = _parseKeywords(json[QuizFields.keywords]);
    final type = switch (json[QuizFields.inputType]) {
      null || QuizFields.singleSelection => InputType.singleSelection,
      QuizFields.multiSelection ||
      QuizFields.multiSelectionAlias => InputType.multiSelection,
      QuizFields.oneliner => InputType.oneliner,
      QuizFields.textBox => InputType.textBox,
      _ => throw const FormatException(ValidationMessages.unknownType),
    };
    if (type == InputType.oneliner || type == InputType.textBox) {
      final expected = answer ?? keywords.join(' ');
      if (expected is! String ||
          expected.trim().isEmpty ||
          !keywords.every((k) => _containsPhrase(expected, k))) {
        throw const FormatException(ValidationMessages.textAnswer);
      }
      return Question(
        id: id,
        text: text,
        options: const [],
        inputType: type,
        correctAnswer: WrittenAnswer(expected),
        keywords: keywords,
      );
    }
    final raw = json[QuizFields.options];
    if (raw is! List ||
        raw.length < 2 ||
        raw.any((v) => v is! String || v.trim().isEmpty)) {
      throw const FormatException(ValidationMessages.choices);
    }
    final options = List<String>.unmodifiable(raw);
    bool valid(Object? i) => i is int && i >= 0 && i < options.length;
    if (type == InputType.singleSelection && answer is int && valid(answer)) {
      return Question(
        id: id,
        text: text,
        options: options,
        correctAnswer: SingleChoice(answer),
      );
    }
    if (type == InputType.multiSelection && keywords.isNotEmpty) {
      final indices = <int>{};
      for (final keyword in keywords) {
        final matches = options.indexed.where(
          (item) => _containsPhrase(item.$2, keyword),
        );
        if (matches.length != 1) {
          throw const FormatException(ValidationMessages.ambiguousKeyword);
        }
        indices.add(matches.single.$1);
      }
      if (answer != null &&
          (answer is! List ||
              answer.length != indices.length ||
              !answer.every(valid) ||
              !answer.toSet().containsAll(indices))) {
        throw const FormatException(ValidationMessages.conflictingAnswers);
      }
      return Question(
        id: id,
        text: text,
        options: options,
        inputType: type,
        keywords: keywords,
        correctAnswer: MultipleChoices(indices),
      );
    }
    if (type == InputType.multiSelection &&
        answer is List &&
        answer.isNotEmpty &&
        answer.every(valid) &&
        answer.toSet().length == answer.length) {
      return Question(
        id: id,
        text: text,
        options: options,
        inputType: type,
        correctAnswer: MultipleChoices(answer.cast<int>()),
      );
    }
    throw const FormatException(ValidationMessages.invalidChoice);
  }

  bool accepts(Answer answer) => switch ((inputType, answer)) {
    (InputType.singleSelection, SingleChoice(:final index)) =>
      index >= 0 && index < options.length,
    (InputType.multiSelection, MultipleChoices(:final indices)) =>
      indices.every((i) => i >= 0 && i < options.length),
    (InputType.textBox || InputType.oneliner, WrittenAnswer()) => true,
    _ => false,
  };
  bool isCorrect(Answer? answer) => switch ((correctAnswer, answer)) {
    (SingleChoice a, SingleChoice b) => a.index == b.index,
    (MultipleChoices a, MultipleChoices b) =>
      a.indices.length == b.indices.length && a.indices.containsAll(b.indices),
    (WrittenAnswer a, WrittenAnswer b) =>
      keywords.isEmpty
          ? a.normalized == b.normalized
          : keywords.every((keyword) => _containsPhrase(b.text, keyword)),
    _ => false,
  };
}

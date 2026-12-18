abstract final class ValidationMessages {
  static const invalidUrl = 'Invalid API_BASE_URL';
  static const expectedArray = 'Expected a JSON array';
  static const uniqueIds = 'Expected objects with unique IDs';
  static const keywords = 'Expected nonempty keywords';
  static const unknownType = 'Unknown question inputType';
  static const textAnswer = 'Expected a text answer';
  static const choices = 'Expected at least two choices';
  static const ambiguousKeyword = 'Each keyword must identify one option';
  static const conflictingAnswers =
      'Checkbox keywords disagree with answer indices';
  static const invalidChoice = 'Invalid answer for choice question';
  static const scoreRange =
      'The score must be between zero and the positive question total.';
}

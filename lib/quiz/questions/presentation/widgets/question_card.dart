import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../../domain/question.dart';

import 'choice_inputs.dart';
import 'text_answer_input.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.answer,
    required this.onChanged,
  });
  final Question question;
  final Answer? answer;
  final ValueChanged<Answer> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppLayout.pagePadding,
            child: Text(
              question.text,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          switch (question.inputType) {
            InputType.textBox || InputType.oneliner => TextAnswerInput(
              initialValue: (answer as WrittenAnswer?)?.text ?? '',
              multiline: question.inputType == InputType.textBox,
              onChanged: (text) => onChanged(WrittenAnswer(text)),
            ),
            InputType.multiSelection => MultipleChoiceInput(
              options: question.options,
              selected: (answer as MultipleChoices?)?.indices ?? const {},
              onChanged: (indices) => onChanged(MultipleChoices(indices)),
            ),
            InputType.singleSelection => SingleChoiceInput(
              options: question.options,
              selected: (answer as SingleChoice?)?.index,
              onChanged: (index) => onChanged(SingleChoice(index)),
            ),
          },
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

class SingleChoiceInput extends StatelessWidget {
  const SingleChoiceInput({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final List<String> options;
  final int? selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<int>(
    groupValue: selected,
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
    child: Column(
      children: [
        for (final (index, label) in options.indexed)
          _OptionTile(
            selected: selected == index,
            child: RadioListTile<int>(
              value: index,
              title: Text(label),
              selected: selected == index,
            ),
          ),
      ],
    ),
  );
}

class MultipleChoiceInput extends StatelessWidget {
  const MultipleChoiceInput({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final List<String> options;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: AppLayout.instructionPadding,
        child: Text(AppStrings.selectAll),
      ),
      for (final (index, label) in options.indexed)
        _OptionTile(
          selected: selected.contains(index),
          child: CheckboxListTile(
            value: selected.contains(index),
            selected: selected.contains(index),
            title: Text(label),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (checked) {
              final updated = {...selected};
              if (checked == true) {
                updated.add(index);
              } else {
                updated.remove(index);
              }
              onChanged(updated);
            },
          ),
        ),
    ],
  );
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.selected, required this.child});
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppLayout.choicePadding,
      child: Material(
        shape: Theme.of(context).answerShape(selected: selected),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

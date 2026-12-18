import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/constants/app_strings.dart';

class TextAnswerInput extends StatelessWidget {
  const TextAnswerInput({
    super.key,
    required this.initialValue,
    required this.multiline,
    required this.onChanged,
  });
  final String initialValue;
  final bool multiline;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppLayout.textInputPadding,
    child: TextFormField(
      initialValue: initialValue,
      maxLines: multiline ? 4 : 1,
      decoration: const InputDecoration(labelText: AppStrings.yourAnswer),
      onChanged: onChanged,
    ),
  );
}

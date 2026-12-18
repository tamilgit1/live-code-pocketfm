import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/constants/app_strings.dart';

class QuizNavigation extends StatelessWidget {
  const QuizNavigation({
    super.key,
    required this.isLastQuestion,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
  });
  final bool isLastQuestion;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppLayout.navigationPadding,
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: AppLayout.smallGap,
        children: [
          OutlinedButton.icon(
            onPressed: onPrevious,
            icon: const Icon(Icons.arrow_back),
            label: const Text(AppStrings.previous),
          ),
          if (isLastQuestion)
            FilledButton(
              onPressed: onSubmit,
              child: const Text(AppStrings.submit),
            )
          else
            FilledButton.icon(
              onPressed: onNext,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: const Text(AppStrings.next),
            ),
        ],
      ),
    ),
  );
}

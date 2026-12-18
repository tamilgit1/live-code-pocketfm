import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/constants/app_strings.dart';

class QuizProgress extends StatelessWidget {
  const QuizProgress({
    super.key,
    required this.currentIndex,
    required this.total,
    required this.answeredCount,
    required this.progress,
  });
  final int currentIndex;
  final int total;
  final int answeredCount;
  final double progress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppLayout.labelSpacing,
          children: [
            Text(AppStrings.questionPosition(currentIndex + 1, total)),
            Text(AppStrings.answeredProgress(answeredCount, progress)),
          ],
        ),
        const SizedBox(height: AppLayout.progressGap),
        TweenAnimationBuilder<double>(
          tween: Tween(end: progress),
          duration: AppLayout.progressDuration,
          builder: (_, value, child) => LinearProgressIndicator(
            value: value,
            semanticsLabel: AppStrings.questionsAnswered,
          ),
        ),
      ],
    ),
  );
}

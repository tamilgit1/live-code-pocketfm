import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/result_model.dart';

class ResultSummaryCard extends StatelessWidget {
  const ResultSummaryCard({super.key, required this.result});

  final ResultModel result;

  @override
  Widget build(BuildContext context) {
    final gradeLabel = switch (result.grade) {
      ResultGrade.fail => AppStrings.fail,
      ResultGrade.pass => AppStrings.passLabel,
      ResultGrade.outstanding => AppStrings.outstanding,
    };

    return Card(
      child: Column(
        children: [
          ListTile(
            title: const Text(AppStrings.totalQuestions),
            trailing: Text(result.totalQuestions.toString()),
          ),
          ListTile(
            title: const Text(AppStrings.correctAnswers),
            trailing: Text(result.correctAnswers.toString()),
          ),
          ListTile(
            title: const Text(AppStrings.wrongAnswers),
            trailing: Text(result.wrongAnswers.toString()),
          ),
          ListTile(
            title: const Text(AppStrings.percentage),
            trailing: Text(AppStrings.scorePercentage(result.percentage)),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text(AppStrings.grade),
            trailing: Text(
              gradeLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

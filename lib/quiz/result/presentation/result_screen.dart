import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_layout.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/result_model.dart';
import 'widgets/result_summary_card.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final ResultModel result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.resultTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: AppLayout.pagePadding,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.resultMaxWidth,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ResultSummaryCard(result: result),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

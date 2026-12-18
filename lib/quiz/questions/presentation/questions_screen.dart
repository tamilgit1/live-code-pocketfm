import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../result/presentation/result_screen.dart';
import 'bloc/questions_bloc.dart';
import 'bloc/questions_event.dart';
import 'bloc/questions_state.dart';
import 'widgets/quiz_pager.dart';

class QuestionsScreen extends StatelessWidget {
  const QuestionsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  final String categoryId;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuestionsBloc, QuestionsState>(
      listenWhen: (_, state) => state is ResultReady,
      listener: (context, state) async {
        if (state is! ResultReady) return;
        // Render the result loader before starting the route transition.
        await WidgetsBinding.instance.endOfFrame;
        if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute<void>(
            builder: (_) => ResultScreen(result: state.result),
          ),
        );
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text(categoryName)),
          body: SafeArea(
            top: false,
            child: switch (state) {
              QuestionsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              FetchingResult() || ResultReady() => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: AppStrings.preparingResult,
                ),
              ),
              QuestionsInProgress(:final questions) when questions.isEmpty =>
                const Center(child: Text(AppStrings.noQuestions)),
              QuestionsError() => Center(
                child: FilledButton(
                  onPressed: () => context.read<QuestionsBloc>().add(
                    GetQuestions(categoryId),
                  ),
                  child: const Text(AppStrings.retryQuestions),
                ),
              ),
              QuestionsInProgress() => QuizPager(
                quiz: state,
                onEvent: context.read<QuestionsBloc>().add,
              ),
            },
          ),
        );
      },
    );
  }
}

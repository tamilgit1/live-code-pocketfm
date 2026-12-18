import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../bloc/questions_event.dart';
import '../bloc/questions_state.dart';
import 'question_card.dart';
import 'quiz_navigation.dart';
import 'quiz_progress.dart';

class QuizPager extends StatefulWidget {
  const QuizPager({super.key, required this.quiz, required this.onEvent});
  final ValueChanged<QuestionsEvent> onEvent;
  final QuestionsInProgress quiz;
  @override
  State<QuizPager> createState() => _PagerState();
}

class _PagerState extends State<QuizPager> {
  late final _controller = PageController(
    initialPage: widget.quiz.currentIndex,
  );
  bool _moving = false;

  @override
  void didUpdateWidget(QuizPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quiz.currentIndex != widget.quiz.currentIndex) {
      FocusScope.of(context).unfocus();
      _moving = true;
      _controller
          .animateToPage(
            widget.quiz.currentIndex,
            duration: AppLayout.pageDuration,
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
            if (mounted) setState(() => _moving = false);
          });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = widget.quiz;
    final send = widget.onEvent;
    final total = quiz.questions.length;
    return Column(
      children: [
        QuizProgress(
          currentIndex: quiz.currentIndex,
          total: total,
          answeredCount: quiz.answeredCount,
          progress: quiz.progress,
        ),
        Expanded(
          child: AbsorbPointer(
            absorbing: _moving,
            child: PageView.builder(
              controller: _controller,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: total,
              itemBuilder: (context, index) {
                final question = quiz.questions[index];
                return SingleChildScrollView(
                  padding: AppLayout.pagePadding,
                  child: QuestionCard(
                    key: ValueKey(question.id),
                    question: question,
                    answer: quiz.answers[question.id],
                    onChanged: (value) =>
                        send(AnswerUpdated(question.id, value)),
                  ),
                );
              },
            ),
          ),
        ),
        QuizNavigation(
          isLastQuestion: quiz.isLastQuestion,
          onPrevious: !_moving && quiz.canGoPrevious
              ? () => send(const PreviousQuestion())
              : null,
          onNext: !_moving && quiz.canGoNext
              ? () => send(const NextQuestion())
              : null,
          onSubmit: !_moving && quiz.canSubmit
              ? () => send(const Submit())
              : null,
        ),
      ],
    );
  }
}

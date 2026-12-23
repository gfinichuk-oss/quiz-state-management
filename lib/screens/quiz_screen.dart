import 'package:flutter/material.dart';

import '../models/quiz_session.dart';
import '../widgets/progress_title.dart';
import '../widgets/question_panel.dart';
import '../widgets/score_badge.dart';

/// Екран питання. ЕТАП 1: усе потрібне приходить через конструктор.
class QuizScreen extends StatelessWidget {
  const QuizScreen({
    super.key,
    required this.session,
    required this.onConfirm,
    required this.onNext,
  });

  final QuizSession session;
  final ValueChanged<int> onConfirm;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ProgressTitle(
          current: session.currentIndex + 1,
          total: session.total,
        ),
        actions: [ScoreBadge(score: session.score, total: session.total)],
      ),
      body: QuestionPanel(
        // Новий ключ на кожне питання: ефемерний вибір скидається.
        key: ValueKey<int>(session.currentIndex),
        question: session.currentQuestion,
        confirmedAnswer: session.currentAnswer,
        isLast: session.isLastQuestion,
        onConfirm: onConfirm,
        onNext: onNext,
      ),
    );
  }
}

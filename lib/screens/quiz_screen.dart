import 'package:flutter/material.dart';

import '../widgets/progress_title.dart';
import '../widgets/question_panel.dart';
import '../widgets/score_badge.dart';

/// Екран питання.
///
/// ЕТАП 2: екран не залежить від стану й не має параметрів - ProgressTitle,
/// ScoreBadge і QuestionPanel самі беруть те, що їм потрібно, із QuizScope.
/// Через це сам екран (Scaffold) не перебудовується під час вікторини.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('build: QuizScreen');
    return Scaffold(
      appBar: AppBar(
        title: const ProgressTitle(),
        actions: const [ScoreBadge()],
      ),
      body: const QuestionPanel(),
    );
  }
}

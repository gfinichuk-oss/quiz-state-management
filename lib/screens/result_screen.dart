import 'package:flutter/material.dart';

import '../models/quiz_session.dart';
import '../widgets/mistake_card.dart';
import '../widgets/result_summary.dart';

/// Екран результату: бали, відсоток, список помилок, «Пройти ще раз».
/// ЕТАП 1: сесія і колбек приходять через конструктор.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.session,
    required this.onRestart,
  });

  final QuizSession session;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final mistakes = session.mistakes;

    return Scaffold(
      appBar: AppBar(title: const Text('Результат')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 1 + (mistakes.isEmpty ? 1 : mistakes.length),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return ResultSummary(
                      score: session.score,
                      total: session.total,
                      percent: session.percent,
                    );
                  }
                  if (mistakes.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text(
                        'Помилок немає. Чудовий результат!',
                        key: ValueKey<String>('no_mistakes'),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return MistakeCard(mistake: mistakes[index - 1]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey<String>('restart_button'),
                  onPressed: onRestart,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Пройти ще раз'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

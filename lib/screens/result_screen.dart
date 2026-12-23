import 'package:flutter/material.dart';

import '../state/quiz_scope.dart';
import '../widgets/mistake_card.dart';
import '../widgets/result_summary.dart';
import 'quiz_screen.dart';

/// Екран результату: бали, відсоток, список помилок, «Пройти ще раз».
///
/// ЕТАП 2: результат обчислюється з відповідей у QuizScope.of(context).session.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('build: ResultScreen');
    final model = QuizScope.of(context);
    final session = model.session;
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
                  onPressed: () {
                    model.restart();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const QuizScreen(),
                      ),
                    );
                  },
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

import 'package:flutter/material.dart';

import '../models/question.dart';

/// Блок після підтвердження: чи правильна відповідь і коментар до питання.
class AnswerFeedback extends StatelessWidget {
  const AnswerFeedback({
    super.key,
    required this.question,
    required this.selectedIndex,
  });

  final Question question;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isCorrect = selectedIndex == question.correctIndex;
    final foreground =
        isCorrect ? scheme.onPrimaryContainer : scheme.onErrorContainer;

    return Container(
      key: const ValueKey<String>('answer_feedback'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCorrect ? scheme.primaryContainer : scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCorrect
                ? 'Правильно!'
                : 'Неправильно. Правильна відповідь: ${question.correctOption}',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: foreground, fontWeight: FontWeight.bold),
          ),
          if (question.explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              question.explanation,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ],
        ],
      ),
    );
  }
}

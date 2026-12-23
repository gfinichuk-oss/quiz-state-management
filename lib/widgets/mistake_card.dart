import 'package:flutter/material.dart';

import '../models/quiz_session.dart';

/// Картка однієї помилки в підсумку.
class MistakeCard extends StatelessWidget {
  const MistakeCard({super.key, required this.mistake});

  final Mistake mistake;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Питання ${mistake.number}. ${mistake.question.text}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cancel, size: 18, color: scheme.error),
                const SizedBox(width: 6),
                Expanded(child: Text('Ваша відповідь: ${mistake.selectedOption}')),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Правильно: ${mistake.question.correctOption}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

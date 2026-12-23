import 'package:flutter/material.dart';

/// Великий підсумок: бали та відсоток.
class ResultSummary extends StatelessWidget {
  const ResultSummary({
    super.key,
    required this.score,
    required this.total,
    required this.percent,
  });

  final int score;
  final int total;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            Text(
              'Ваш результат',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            Text(
              '$score / $total',
              key: const ValueKey<String>('result_score'),
              style: theme.textTheme.displayMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '$percent%',
              key: const ValueKey<String>('result_percent'),
              style: theme.textTheme.headlineSmall
                  ?.copyWith(color: scheme.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}

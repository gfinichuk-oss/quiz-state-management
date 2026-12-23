import 'package:flutter/material.dart';

import '../state/quiz_scope.dart';

/// Бейдж із поточним рахунком для AppBar: «Рахунок: N / M».
///
/// ЕТАП 2: бере дані із QuizScope.of(context), без параметрів.
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('build: ScoreBadge');
    final session = QuizScope.of(context).session;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Chip(
        avatar: const Icon(Icons.star, size: 18),
        label: Text('Рахунок: ${session.score} / ${session.total}'),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

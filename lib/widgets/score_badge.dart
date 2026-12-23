import 'package:flutter/material.dart';

/// Бейдж із поточним рахунком для AppBar: «Рахунок: N / M».
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key, required this.score, required this.total});

  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Chip(
        avatar: const Icon(Icons.star, size: 18),
        label: Text('Рахунок: $score / $total'),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

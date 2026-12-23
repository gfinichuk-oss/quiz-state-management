import 'package:flutter/material.dart';

import '../state/quiz_scope.dart';

/// Заголовок AppBar: «Питання N з M».
///
/// ЕТАП 2: бере дані із QuizScope.of(context), без параметрів.
class ProgressTitle extends StatelessWidget {
  const ProgressTitle({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('build: ProgressTitle');
    final session = QuizScope.of(context).session;
    return Text('Питання ${session.currentIndex + 1} з ${session.total}');
  }
}

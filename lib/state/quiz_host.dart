import 'package:flutter/material.dart';

import '../models/quiz_questions.dart';
import '../models/quiz_session.dart';
import '../screens/quiz_screen.dart';
import '../screens/result_screen.dart';

/// ЕТАП 1: спільний стан піднято сюди - до найближчого спільного предка
/// екранів питання і результату.
///
/// Підтверджені відповіді потрібні і AppBar (рахунок), і панелі питання, і
/// екрану результату, тому вони живуть тут і передаються вниз конструкторами,
/// а зміни йдуть угору колбеками [_confirm], [_next], [_restart].
class QuizHost extends StatefulWidget {
  const QuizHost({super.key});

  @override
  State<QuizHost> createState() => _QuizHostState();
}

class _QuizHostState extends State<QuizHost> {
  QuizSession _session = const QuizSession(questions: quizQuestions);

  void _confirm(int optionIndex) {
    setState(() => _session = _session.confirm(optionIndex));
  }

  void _next() {
    setState(() => _session = _session.next());
  }

  void _restart() {
    setState(() => _session = _session.restart());
  }

  @override
  Widget build(BuildContext context) {
    if (_session.finished) {
      return ResultScreen(session: _session, onRestart: _restart);
    }
    return QuizScreen(session: _session, onConfirm: _confirm, onNext: _next);
  }
}

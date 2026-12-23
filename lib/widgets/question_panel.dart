import 'package:flutter/material.dart';

import '../models/question.dart';
import '../screens/result_screen.dart';
import '../state/quiz_model.dart';
import '../state/quiz_scope.dart';
import 'answer_feedback.dart';
import 'option_tile.dart';

/// Питання з варіантами та кнопкою дії.
///
/// ЕТАП 2. Жодних параметрів: спільний стан береться з QuizScope.of(context).
/// Обраний, але ще не підтверджений варіант лишається ефемерним станом у
/// [State] і змінюється через setState.
class QuestionPanel extends StatefulWidget {
  const QuestionPanel({super.key});

  @override
  State<QuestionPanel> createState() => _QuestionPanelState();
}

class _QuestionPanelState extends State<QuestionPanel> {
  /// Ефемерний стан: вибір підсвічується, але ще не зафіксований.
  int? _selected;

  /// Для якого питання зараз показано панель - щоб скинути вибір при переході.
  int? _shownIndex;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final index = QuizScope.of(context).session.currentIndex;
    if (_shownIndex != index) {
      _shownIndex = index;
      _selected = null;
    }
  }

  OptionStatus _statusFor(int index, Question question, int? confirmed) {
    if (confirmed != null) {
      if (index == question.correctIndex) return OptionStatus.correct;
      if (index == confirmed) return OptionStatus.wrong;
      return OptionStatus.dimmed;
    }
    return index == _selected ? OptionStatus.selected : OptionStatus.idle;
  }

  void _goNext(QuizModel model) {
    model.next();
    if (model.session.finished) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const ResultScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: QuestionPanel');
    final model = QuizScope.of(context);
    final session = model.session;
    final question = session.currentQuestion;
    final confirmed = session.currentAnswer;
    final selected = _selected;

    VoidCallback? action;
    if (confirmed != null) {
      action = () => _goNext(model);
    } else if (selected != null) {
      action = () => model.confirm(selected);
    }

    final String label;
    if (confirmed == null) {
      label = 'Підтвердити';
    } else {
      label = session.isLastQuestion ? 'Показати результат' : 'Наступне питання';
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                question.text,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < question.options.length; i++)
                OptionTile(
                  key: ValueKey<String>('option_$i'),
                  label: question.options[i],
                  status: _statusFor(i, question, confirmed),
                  onTap: confirmed == null
                      ? () => setState(() => _selected = i)
                      : null,
                ),
              if (confirmed != null) ...[
                const SizedBox(height: 6),
                AnswerFeedback(question: question, selectedIndex: confirmed),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: ValueKey<String>(
                  confirmed == null ? 'confirm_button' : 'next_button',
                ),
                onPressed: action,
                child: Text(label),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

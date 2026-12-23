import 'package:flutter/material.dart';

import '../models/question.dart';
import 'answer_feedback.dart';
import 'option_tile.dart';

/// Питання з варіантами та кнопкою дії.
///
/// ЕТАП 1. Підтверджена відповідь і колбеки приходять від предка через
/// конструктор. Обраний, але ще не підтверджений варіант - ефемерний стан,
/// який живе тут, у [State], і змінюється через setState.
class QuestionPanel extends StatefulWidget {
  const QuestionPanel({
    super.key,
    required this.question,
    required this.confirmedAnswer,
    required this.isLast,
    required this.onConfirm,
    required this.onNext,
  });

  final Question question;

  /// Підтверджена відповідь на це питання (`null`, поки не підтверджено).
  final int? confirmedAnswer;
  final bool isLast;
  final ValueChanged<int> onConfirm;
  final VoidCallback onNext;

  @override
  State<QuestionPanel> createState() => _QuestionPanelState();
}

class _QuestionPanelState extends State<QuestionPanel> {
  /// Ефемерний стан: вибір підсвічується, але ще не зафіксований.
  int? _selected;

  OptionStatus _statusFor(int index) {
    final confirmed = widget.confirmedAnswer;
    if (confirmed != null) {
      if (index == widget.question.correctIndex) return OptionStatus.correct;
      if (index == confirmed) return OptionStatus.wrong;
      return OptionStatus.dimmed;
    }
    return index == _selected ? OptionStatus.selected : OptionStatus.idle;
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final confirmed = widget.confirmedAnswer;
    final selected = _selected;

    VoidCallback? action;
    if (confirmed != null) {
      action = widget.onNext;
    } else if (selected != null) {
      action = () => widget.onConfirm(selected);
    }

    final String label;
    if (confirmed == null) {
      label = 'Підтвердити';
    } else {
      label = widget.isLast ? 'Показати результат' : 'Наступне питання';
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
                  status: _statusFor(i),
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

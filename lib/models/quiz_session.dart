import 'package:flutter/foundation.dart';

import 'question.dart';

/// Помилка в підсумку: яке питання і який варіант обрав користувач.
@immutable
class Mistake {
  const Mistake({
    required this.number,
    required this.question,
    required this.selectedIndex,
  });

  /// Номер питання, починаючи з 1.
  final int number;
  final Question question;
  final int selectedIndex;

  String get selectedOption => question.options[selectedIndex];
}

/// Знімок стану вікторини. Незмінний: кожна дія повертає новий об'єкт.
///
/// Зберігаються лише підтверджені відповіді ([answers]) та позиція
/// ([currentIndex]). Бали, відсоток і список помилок обчислюються з них,
/// окремих полів для результату немає.
@immutable
class QuizSession {
  const QuizSession({
    required this.questions,
    this.answers = const <int>[],
    this.currentIndex = 0,
    this.finished = false,
  });

  final List<Question> questions;

  /// Підтверджені відповіді: `answers[i]` - індекс варіанта для питання `i`.
  final List<int> answers;

  /// Номер поточного питання (з 0). Після останнього питання не виходить за межі.
  final int currentIndex;

  /// `true`, коли користувач пройшов останнє питання і переходить до результату.
  final bool finished;

  int get total => questions.length;

  Question get currentQuestion => questions[currentIndex];

  bool get isLastQuestion => currentIndex == total - 1;

  /// Поточну відповідь підтверджено, але до наступного питання ще не перейшли.
  bool get isRevealed => answers.length > currentIndex;

  /// Підтверджена відповідь на поточне питання або `null`.
  int? get currentAnswer => isRevealed ? answers[currentIndex] : null;

  int get score {
    var result = 0;
    for (var i = 0; i < answers.length; i++) {
      if (answers[i] == questions[i].correctIndex) result++;
    }
    return result;
  }

  int get percent => total == 0 ? 0 : (score * 100 / total).round();

  List<Mistake> get mistakes {
    final result = <Mistake>[];
    for (var i = 0; i < answers.length; i++) {
      if (answers[i] != questions[i].correctIndex) {
        result.add(Mistake(
          number: i + 1,
          question: questions[i],
          selectedIndex: answers[i],
        ));
      }
    }
    return result;
  }

  /// Фіксує відповідь на поточне питання. Повторне підтвердження ігнорується.
  QuizSession confirm(int optionIndex) {
    if (finished || isRevealed) return this;
    return _copy(answers: List<int>.unmodifiable(<int>[...answers, optionIndex]));
  }

  /// Переходить до наступного питання або завершує вікторину.
  QuizSession next() {
    if (finished || !isRevealed) return this;
    if (isLastQuestion) return _copy(finished: true);
    return _copy(currentIndex: currentIndex + 1);
  }

  /// Нова вікторина з тими самими питаннями.
  QuizSession restart() => QuizSession(questions: questions);

  QuizSession _copy({List<int>? answers, int? currentIndex, bool? finished}) {
    return QuizSession(
      questions: questions,
      answers: answers ?? this.answers,
      currentIndex: currentIndex ?? this.currentIndex,
      finished: finished ?? this.finished,
    );
  }
}

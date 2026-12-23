import 'package:flutter/foundation.dart';

import '../models/question.dart';
import '../models/quiz_questions.dart';
import '../models/quiz_session.dart';

/// Спільний стан вікторини (стан застосунку): підтверджені відповіді та позиція.
///
/// ЕТАП 2. Стан винесено зі StatefulWidget у [ChangeNotifier]. Усі зміни йдуть
/// через методи нижче; після кожної зміни викликається [notifyListeners].
/// Ефемерний вибір (ще не підтверджений варіант) сюди не потрапляє.
class QuizModel extends ChangeNotifier {
  QuizModel({List<Question> questions = quizQuestions})
      : _session = QuizSession(questions: questions);

  QuizSession _session;

  QuizSession get session => _session;

  /// Фіксує відповідь на поточне питання.
  void confirm(int optionIndex) => _update(_session.confirm(optionIndex));

  /// Наступне питання або завершення вікторини.
  void next() => _update(_session.next());

  /// «Пройти ще раз»: скидає стан без перезапуску застосунку.
  void restart() => _update(_session.restart());

  void _update(QuizSession updated) {
    if (identical(updated, _session)) return; // нічого не змінилося
    _session = updated;
    notifyListeners();
  }
}

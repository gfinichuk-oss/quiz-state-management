import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_state_app/models/question.dart';
import 'package:quiz_state_app/models/quiz_questions.dart';
import 'package:quiz_state_app/models/quiz_session.dart';

void main() {
  const session = QuizSession(questions: quizQuestions);

  group('quizQuestions', () {
    test('має 8-10 питань із 3-4 варіантами й коректним індексом', () {
      expect(quizQuestions.length, inInclusiveRange(8, 10));
      for (final q in quizQuestions) {
        expect(q.options.length, inInclusiveRange(3, 4));
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        expect(q.text, isNotEmpty);
      }
    });

    test('правильні відповіді не стоять завжди на одному місці', () {
      final positions = quizQuestions.map((q) => q.correctIndex).toSet();
      expect(positions.length, greaterThan(2));
    });
  });

  group('QuizSession', () {
    test('початковий стан', () {
      expect(session.currentIndex, 0);
      expect(session.answers, isEmpty);
      expect(session.score, 0);
      expect(session.isRevealed, isFalse);
      expect(session.currentAnswer, isNull);
      expect(session.finished, isFalse);
    });

    test('confirm фіксує відповідь і не змінює вихідний об\'єкт', () {
      final after = session.confirm(2);
      expect(after.answers, <int>[2]);
      expect(after.isRevealed, isTrue);
      expect(after.currentAnswer, 2);
      expect(session.answers, isEmpty);
    });

    test('повторне підтвердження того ж питання ігнорується', () {
      final once = session.confirm(0);
      final twice = once.confirm(3);
      expect(twice.answers, <int>[0]);
    });

    test('next працює лише після підтвердження', () {
      expect(session.next().currentIndex, 0);
      final moved = session.confirm(0).next();
      expect(moved.currentIndex, 1);
      expect(moved.isRevealed, isFalse);
    });

    test('відповіді є незмінним списком', () {
      expect(() => session.confirm(0).answers.add(1), throwsUnsupportedError);
    });

    test('результат обчислюється з відповідей', () {
      var s = session;
      for (var i = 0; i < quizQuestions.length; i++) {
        final q = quizQuestions[i];
        // Перші два питання - помилково, решта - правильно.
        final choice = i < 2 ? (q.correctIndex + 1) % q.options.length : q.correctIndex;
        s = s.confirm(choice).next();
      }
      expect(s.finished, isTrue);
      expect(s.score, quizQuestions.length - 2);
      expect(s.percent, ((quizQuestions.length - 2) * 100 / quizQuestions.length).round());
      expect(s.mistakes.map((m) => m.number), <int>[1, 2]);
      expect(s.mistakes.first.selectedOption, isNot(quizQuestions.first.correctOption));
    });

    test('індекс не виходить за межі після останнього питання', () {
      var s = session;
      for (final q in quizQuestions) {
        s = s.confirm(q.correctIndex).next();
      }
      expect(s.finished, isTrue);
      expect(s.currentIndex, quizQuestions.length - 1);
      expect(s.percent, 100);
      expect(s.mistakes, isEmpty);
    });

    test('restart повертає початковий стан', () {
      final s = session.confirm(0).next().restart();
      expect(s.answers, isEmpty);
      expect(s.currentIndex, 0);
      expect(s.finished, isFalse);
    });

    test('порожній набір питань не ламає відсоток', () {
      const empty = QuizSession(questions: <Question>[]);
      expect(empty.percent, 0);
      expect(empty.score, 0);
    });
  });
}

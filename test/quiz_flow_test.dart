import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_state_app/app.dart';
import 'package:quiz_state_app/models/quiz_questions.dart';

const _confirm = ValueKey<String>('confirm_button');
const _next = ValueKey<String>('next_button');
const _restart = ValueKey<String>('restart_button');

Future<void> _openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const QuizApp());
}

/// Обирає варіант, підтверджує і переходить далі.
Future<void> _answer(WidgetTester tester, int option) async {
  await tester.tap(find.byKey(ValueKey<String>('option_$option')));
  await tester.pump();
  await tester.tap(find.byKey(_confirm));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(_next));
  await tester.pumpAndSettle();
}

int _wrongFor(int questionIndex) {
  final q = quizQuestions[questionIndex];
  return (q.correctIndex + 1) % q.options.length;
}

void main() {
  testWidgets('початковий екран: прогрес і рахунок в AppBar', (tester) async {
    await _openApp(tester);

    expect(find.text('Питання 1 з 10'), findsOneWidget);
    expect(find.text('Рахунок: 0 / 10'), findsOneWidget);
    expect(find.text(quizQuestions.first.text), findsOneWidget);
    expect(find.text('Підтвердити'), findsOneWidget);
  });

  testWidgets('вибір підсвічується, але фіксується лише кнопкою', (tester) async {
    await _openApp(tester);

    // Поки нічого не вибрано, кнопка неактивна.
    expect(tester.widget<FilledButton>(find.byKey(_confirm)).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey<String>('option_0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('option_2')));
    await tester.pump();

    expect(tester.widget<FilledButton>(find.byKey(_confirm)).onPressed, isNotNull);
    // Нічого не зафіксовано: ні відгуку, ні рахунку, ні переходу.
    expect(find.byKey(const ValueKey<String>('answer_feedback')), findsNothing);
    expect(find.text('Рахунок: 0 / 10'), findsOneWidget);
    expect(find.text('Питання 1 з 10'), findsOneWidget);
  });

  testWidgets('після підтвердження видно правильну відповідь', (tester) async {
    await _openApp(tester);

    await tester.tap(find.byKey(ValueKey<String>('option_${_wrongFor(0)}')));
    await tester.pump();
    await tester.tap(find.byKey(_confirm));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('answer_feedback')), findsOneWidget);
    expect(find.textContaining('Неправильно. Правильна відповідь:'), findsOneWidget);
    expect(find.text('Рахунок: 0 / 10'), findsOneWidget);
    expect(find.text('Наступне питання'), findsOneWidget);
  });

  testWidgets('правильна відповідь збільшує рахунок, далі - наступне питання',
      (tester) async {
    await _openApp(tester);

    await _answer(tester, quizQuestions[0].correctIndex);

    expect(find.text('Питання 2 з 10'), findsOneWidget);
    expect(find.text('Рахунок: 1 / 10'), findsOneWidget);
    expect(find.text(quizQuestions[1].text), findsOneWidget);
    // Вибір з попереднього питання не переноситься на нове.
    expect(tester.widget<FilledButton>(find.byKey(_confirm)).onPressed, isNull);
  });

  testWidgets('ідеальне проходження: 100% і без помилок', (tester) async {
    await _openApp(tester);

    for (final q in quizQuestions) {
      await _answer(tester, q.correctIndex);
    }

    expect(find.text('Результат'), findsOneWidget);
    expect(find.text('10 / 10'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('no_mistakes')), findsOneWidget);
  });

  testWidgets('помилки потрапляють у список, «Пройти ще раз» скидає стан',
      (tester) async {
    await _openApp(tester);

    for (var i = 0; i < quizQuestions.length; i++) {
      await _answer(tester, i < 2 ? _wrongFor(i) : quizQuestions[i].correctIndex);
    }

    expect(find.text('8 / 10'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.textContaining('Питання 1. '), findsOneWidget);
    expect(find.textContaining('Питання 2. '), findsOneWidget);

    await tester.tap(find.byKey(_restart));
    await tester.pumpAndSettle();

    expect(find.text('Питання 1 з 10'), findsOneWidget);
    expect(find.text('Рахунок: 0 / 10'), findsOneWidget);
    expect(find.text(quizQuestions.first.text), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(_confirm)).onPressed, isNull);
  });
}

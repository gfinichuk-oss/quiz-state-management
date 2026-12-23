import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_state_app/models/quiz_questions.dart';
import 'package:quiz_state_app/state/quiz_model.dart';
import 'package:quiz_state_app/state/quiz_scope.dart';

void main() {
  group('QuizModel', () {
    test('повідомляє слухачів після confirm, next і restart', () {
      final model = QuizModel();
      addTearDown(model.dispose);
      var notifications = 0;
      model.addListener(() => notifications++);

      model.confirm(0);
      expect(notifications, 1);
      expect(model.session.answers, <int>[0]);

      model.next();
      expect(notifications, 2);
      expect(model.session.currentIndex, 1);

      model.restart();
      expect(notifications, 3);
      expect(model.session.answers, isEmpty);
      expect(model.session.currentIndex, 0);
    });

    test('не повідомляє, якщо дія нічого не змінила', () {
      final model = QuizModel();
      addTearDown(model.dispose);
      var notifications = 0;
      model.addListener(() => notifications++);

      model.next(); // немає підтвердженої відповіді
      model.confirm(1);
      model.confirm(2); // повторне підтвердження
      expect(notifications, 1);
      expect(model.session.answers, <int>[1]);
    });

    test('використовує набір питань із константи', () {
      final model = QuizModel();
      addTearDown(model.dispose);
      expect(model.session.questions, same(quizQuestions));
    });
  });

  group('QuizScope', () {
    testWidgets('of(context) перебудовує лише підписаний віджет', (tester) async {
      final model = QuizModel();
      addTearDown(model.dispose);
      var listening = 0;
      var notListening = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: QuizScope(
            model: model,
            child: Column(
              children: [
                Builder(builder: (context) {
                  listening++;
                  return Text('${QuizScope.of(context).session.answers.length}');
                }),
                Builder(builder: (context) {
                  notListening++;
                  QuizScope.of(context, listen: false);
                  return const Text('static');
                }),
              ],
            ),
          ),
        ),
      );
      expect(listening, 1);
      expect(notListening, 1);

      model.confirm(0);
      await tester.pump();

      expect(listening, 2);
      expect(notListening, 1);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('без QuizScope угорі of() падає з assert', (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(Builder(builder: (context) {
        captured = context;
        return const SizedBox();
      }));

      expect(() => QuizScope.of(captured), throwsAssertionError);
    });
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_state_app/app.dart';
import 'package:quiz_state_app/models/quiz_questions.dart';

/// Доказ точкових перебудов на етапі 2.
///
/// Тест збирає виклики debugPrint('build: ...') із build() ключових віджетів,
/// перевіряє, що саме перебудовується після кожної дії, і (за змінної
/// середовища REBUILD_LOG=1) записує журнал у docs/rebuild-log.txt для README.
void main() {
  testWidgets('після дії перебудовуються лише потрібні віджети', (tester) async {
    final log = <String>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && message.startsWith('build: ')) log.add(message);
    };
    addTearDown(() => debugPrint = original);

    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final report = StringBuffer()
      ..writeln('Журнал перебудов (етап 2). Рядок "build: X" - виклик build() віджета X.')
      ..writeln();

    /// Забирає накопичені записи й додає їх до звіту під назвою дії.
    List<String> take(String action) {
      final entries = List<String>.of(log);
      log.clear();
      report.writeln('Дія: $action');
      if (entries.isEmpty) report.writeln('  (жодного build)');
      for (final e in entries) {
        report.writeln('  $e');
      }
      report.writeln();
      return entries;
    }

    Future<void> tapKey(String key, {bool settle = true}) async {
      await tester.tap(find.byKey(ValueKey<String>(key)));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
      }
    }

    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();
    expect(
      take('запуск застосунку'),
      containsAll(<String>[
        'build: QuizApp',
        'build: QuizScreen',
        'build: ProgressTitle',
        'build: ScoreBadge',
        'build: QuestionPanel',
      ]),
    );

    // Вибір варіанта: ефемерний стан, setState усередині QuestionPanel.
    await tapKey('option_0', settle: false);
    expect(
      take('вибір варіанта (ще без підтвердження)'),
      <String>['build: QuestionPanel'],
    );

    // Підтвердження: змінюється спільний стан, notifyListeners().
    await tapKey('confirm_button');
    final confirm = take('кнопка «Підтвердити» (спільний стан змінився)');
    expect(
      confirm,
      unorderedEquals(<String>[
        'build: ProgressTitle',
        'build: ScoreBadge',
        'build: QuestionPanel',
      ]),
    );
    expect(confirm, isNot(contains('build: QuizApp')));
    expect(confirm, isNot(contains('build: QuizScreen')));

    // Наступне питання.
    await tapKey('next_button');
    expect(
      take('кнопка «Наступне питання»'),
      unorderedEquals(<String>[
        'build: ProgressTitle',
        'build: ScoreBadge',
        'build: QuestionPanel',
      ]),
    );

    // Проходимо решту питань, окремо журналимо лише останній перехід.
    for (var i = 1; i < quizQuestions.length; i++) {
      await tapKey('option_${quizQuestions[i].correctIndex}', settle: false);
      await tapKey('confirm_button');
      if (i < quizQuestions.length - 1) {
        await tapKey('next_button');
      }
    }
    log.clear();
    await tapKey('next_button');
    final finish = take('кнопка «Показати результат» (перехід на екран результату)');
    expect(finish, contains('build: ResultScreen'));
    expect(finish, isNot(contains('build: QuizApp')));
    expect(finish, isNot(contains('build: QuizScreen')));

    // «Пройти ще раз»: скидає стан без перезапуску застосунку.
    await tapKey('restart_button');
    final restart = take('кнопка «Пройти ще раз» (скидання без перезапуску)');
    expect(restart, contains('build: QuizScreen'));
    expect(restart, isNot(contains('build: QuizApp')));
    expect(find.text('Питання 1 з 10'), findsOneWidget);
    expect(find.text('Рахунок: 0 / 10'), findsOneWidget);

    if (Platform.environment['REBUILD_LOG'] == '1') {
      File('docs/rebuild-log.txt').writeAsStringSync(report.toString());
    }

    // debugPrint має бути відновлений ДО кінця тіла тесту: інваріанти
    // TestWidgetsFlutterBinding перевіряються раніше, ніж спрацюють tearDown.
    debugPrint = original;
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_state_app/app.dart';
import 'package:quiz_state_app/models/quiz_questions.dart';

/// Генерує docs/screenshots/*.png зі справжнім рендерингом застосунку.
///
/// Запуск: SCREENSHOTS=1 flutter test --update-goldens test/screenshots
/// Звичайний `flutter test` ці тести пропускає.
Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader(family);
  for (final f in files) {
    final file = File('$root/bin/cache/artifacts/material_fonts/$f');
    if (file.existsSync()) {
      loader.addFont(Future<ByteData>.value(
          ByteData.view(file.readAsBytesSync().buffer)));
    }
  }
  await loader.load();
}

final bool _enabled = Platform.environment['SCREENSHOTS'] == '1';

void main() {
  setUpAll(() async {
    await _loadFont(
        'Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey<String>(key)));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, int option) async {
    await tapKey(tester, 'option_$option');
    await tapKey(tester, 'confirm_button');
    await tapKey(tester, 'next_button');
  }

  int wrongFor(int i) {
    final q = quizQuestions[i];
    return (q.correctIndex + 1) % q.options.length;
  }

  Future<void> shoot(WidgetTester tester, String name) {
    return expectLater(
      find.byType(QuizApp),
      matchesGoldenFile('../../docs/screenshots/$name.png'),
    );
  }

  testWidgets('screens', (tester) async {
    tester.view.physicalSize = const Size(780, 1688); // 390x844 @2x
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();

    // Питання 1: помилка, питання 2: правильно.
    await answer(tester, wrongFor(0));
    await answer(tester, quizQuestions[1].correctIndex);

    // Питання 3: варіант підсвічено, але не підтверджено.
    await tapKey(tester, 'option_${wrongFor(2)}');
    await shoot(tester, '1-question');

    // Після підтвердження видно правильну відповідь.
    await tapKey(tester, 'confirm_button');
    await shoot(tester, '2-answer');
    await tapKey(tester, 'next_button');

    // Решту питань - правильно (одне питання вже було з помилкою).
    for (var i = 3; i < quizQuestions.length; i++) {
      await answer(tester, quizQuestions[i].correctIndex);
    }
    await shoot(tester, '3-result');
  }, skip: !_enabled);
}

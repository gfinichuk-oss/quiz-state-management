import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_state_app/app.dart';

// Файл потрібен ще й тому, що `flutter create .` не створює власний
// шаблонний widget_test.dart, якщо такий файл уже є.
void main() {
  testWidgets('застосунок запускається й показує перше питання', (tester) async {
    await tester.pumpWidget(const QuizApp());

    expect(find.text('Питання 1 з 10'), findsOneWidget);
  });
}

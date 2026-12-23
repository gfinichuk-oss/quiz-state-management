import 'package:flutter/widgets.dart';

import 'quiz_model.dart';

/// Надає [QuizModel] усьому піддереву. Без пакетів: лише [InheritedNotifier].
///
/// Віджети, що викликають [QuizScope.of], підписуються на модель і
/// перебудовуються після кожного notifyListeners(); решта дерева не чіпається.
class QuizScope extends InheritedNotifier<QuizModel> {
  const QuizScope({
    super.key,
    required QuizModel model,
    required super.child,
  }) : super(notifier: model);

  /// Найближча модель угорі по дереву.
  ///
  /// `listen: true` (за замовчуванням) підписує віджет на зміни - викликайте
  /// з build(). Усередині обробників подій використовуйте `listen: false`:
  /// там підписка не потрібна.
  static QuizModel of(BuildContext context, {bool listen = true}) {
    final QuizScope? scope = listen
        ? context.dependOnInheritedWidgetOfExactType<QuizScope>()
        : context.getInheritedWidgetOfExactType<QuizScope>();
    assert(scope != null, 'QuizScope не знайдено вище по дереву віджетів');
    return scope!.notifier!;
  }
}

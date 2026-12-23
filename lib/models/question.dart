import 'package:flutter/foundation.dart';

/// Питання вікторини. Незмінний клас: усі поля final, конструктор const.
@immutable
class Question {
  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    this.explanation = '',
  });

  /// Текст питання.
  final String text;

  /// Варіанти відповіді (3-4 елементи).
  final List<String> options;

  /// Індекс правильного варіанта в [options].
  final int correctIndex;

  /// Короткий коментар, який показується після підтвердження відповіді.
  final String explanation;

  String get correctOption => options[correctIndex];
}

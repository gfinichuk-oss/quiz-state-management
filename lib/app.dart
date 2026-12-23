import 'package:flutter/material.dart';

import 'screens/quiz_screen.dart';
import 'state/quiz_model.dart';
import 'state/quiz_scope.dart';

/// Корінь застосунку: володіє [QuizModel] і надає його через [QuizScope].
class QuizApp extends StatefulWidget {
  const QuizApp({super.key});

  @override
  State<QuizApp> createState() => _QuizAppState();
}

class _QuizAppState extends State<QuizApp> {
  late final QuizModel _model;

  @override
  void initState() {
    super.initState();
    _model = QuizModel();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: QuizApp');
    return QuizScope(
      model: _model,
      child: MaterialApp(
        title: 'Вікторина Flutter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const QuizScreen(),
      ),
    );
  }
}

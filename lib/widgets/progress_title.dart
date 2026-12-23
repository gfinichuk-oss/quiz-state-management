import 'package:flutter/material.dart';

/// Заголовок AppBar: «Питання N з M».
class ProgressTitle extends StatelessWidget {
  const ProgressTitle({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Text('Питання $current з $total');
  }
}

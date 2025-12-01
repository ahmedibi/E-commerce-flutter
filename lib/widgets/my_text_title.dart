import 'package:flutter/material.dart';

class MyTextTitle extends StatelessWidget {
  final String text;

  const MyTextTitle({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.grey.shade800,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

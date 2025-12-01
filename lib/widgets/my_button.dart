import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final String btnText;
  final VoidCallback? onPressed;
  final VoidCallback? favOnPressed;
  final bool isFav;

  const MyButton({
    super.key,
    required this.btnText,
    required this.onPressed,
    this.favOnPressed,
    this.isFav = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: isDark ? 0 : 3,
            ),
            onPressed: onPressed,
            child: Text(
              btnText,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (isFav)
          Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                Icons.favorite,
                color: Colors.pinkAccent,
              ),
              onPressed: favOnPressed,
            ),
          ),
      ],
    );
  }
}

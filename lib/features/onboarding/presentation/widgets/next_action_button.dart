import 'package:flutter/material.dart';

class NextActionButton extends StatelessWidget {
  const NextActionButton({
    super.key,
    required this.onPressed,
    this.label = 'Next',
    this.backgroundColor = const Color(0xFF006FFD),
    this.disabledBackgroundColor,
  });

  final VoidCallback? onPressed;
  final String label;
  final Color backgroundColor;
  final Color? disabledBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: disabledBackgroundColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
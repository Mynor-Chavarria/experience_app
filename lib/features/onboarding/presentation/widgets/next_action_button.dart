import 'package:flutter/material.dart';

class NextActionButton extends StatelessWidget {
  const NextActionButton({
    super.key,
    required this.onPressed,
    this.label = 'Next',
    this.backgroundColor = const Color(0xFF006FFD),
    this.disabledBackgroundColor,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final Color backgroundColor;
  final Color? disabledBackgroundColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: disabledBackgroundColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Text(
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

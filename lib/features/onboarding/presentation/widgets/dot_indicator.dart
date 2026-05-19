import 'package:flutter/material.dart';

class DotIndicator extends StatelessWidget {
  final int totalDots;
  final int currentIndex;

  const DotIndicator({
    super.key,
    required this.totalDots,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: List.generate(totalDots, (index) {
          final isActive = index == currentIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFF006FFD)
                  : const Color(0xFFD0D5E8),
              borderRadius: BorderRadius.circular(24),
            ),
          );
        }),
      ),
    );
  }
}

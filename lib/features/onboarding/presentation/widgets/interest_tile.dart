import 'package:flutter/material.dart';
import '../../domain/entities/interest_entity.dart';

class InterestTile extends StatelessWidget {
  final InterestEntity interest;
  final VoidCallback onTap;

  const InterestTile({
    super.key,
    required this.interest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = interest.isSelected;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF2FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFFEAF2FF) : const Color(0xFFE2E4EC),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              interest.name,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF1A1D2E),
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 18, color: Color(0xFF006FFD)),
          ],
        ),
      ),
    );
  }
}

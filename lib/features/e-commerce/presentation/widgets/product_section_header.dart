import 'package:flutter/material.dart';

class ProductSectionHeader extends StatelessWidget {
  const ProductSectionHeader({
    super.key,
    required this.title,
    this.actionLabel = 'See more',
    this.onTap,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 36 / 2,
              fontWeight: FontWeight.w700,
              color: Color(0xFF101116),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onTap,
            child: Text(
              actionLabel,
              style: const TextStyle(
                fontSize: 27 / 2,
                fontWeight: FontWeight.w600,
                color: Color(0xFF006FFD),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

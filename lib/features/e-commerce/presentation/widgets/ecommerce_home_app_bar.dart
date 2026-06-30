import 'package:flutter/material.dart';

class EcommerceHomeAppBar extends StatelessWidget {
  const EcommerceHomeAppBar({
    super.key,
    required this.cartCount,
    required this.onCartTap,
    required this.onSignOutTap,
  });

  final int cartCount;
  final VoidCallback onCartTap;
  final VoidCallback onSignOutTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 14),
      child: Row(
        children: [
          IconButton(
            onPressed: onSignOutTap,
            icon: const Icon(
              Icons.logout_rounded,
              size: 28,
              color: Color(0xFF2D2E33),
            ),
            tooltip: 'Sign out',
          ),
          const Spacer(),
          const Icon(Icons.favorite_border, size: 34, color: Color(0xFF2D2E33)),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onCartTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 32,
                  color: Color(0xFF2D2E33),
                ),
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF006FFD),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

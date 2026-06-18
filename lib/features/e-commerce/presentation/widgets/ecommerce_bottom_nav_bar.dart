import 'package:flutter/material.dart';

class EcommerceBottomNavBar extends StatelessWidget {
  const EcommerceBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  static const _items = [
    ('Explore', Icons.explore),
    ('Categories', Icons.grid_view_rounded),
    ('Stores', Icons.storefront_outlined),
    ('Profile', Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE7EAF2))),
        ),
        child: Row(
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final isActive = currentIndex == index;
            final color = isActive
                ? const Color(0xFF006FFD)
                : const Color(0xFFC5C9D4);

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF006FFD)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item.$2,
                        size: 22,
                        color: isActive ? Colors.white : color,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      style: TextStyle(
                        fontSize: 14,
                        color: isActive
                            ? const Color(0xFF2D2E33)
                            : const Color(0xFF7D808A),
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

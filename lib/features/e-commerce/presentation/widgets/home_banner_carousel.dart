import 'package:flutter/material.dart';

import '../../domain/entities/banner_entity.dart';

class HomeBannerCarousel extends StatelessWidget {
  const HomeBannerCarousel({
    super.key,
    required this.banners,
    required this.currentIndex,
    required this.onPageChanged,
    required this.controller,
  });

  final List<BannerEntity> banners;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final PageController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: controller,
            itemCount: banners.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 0),
                color: const Color(0xFFD8E2F0),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_outlined,
                  size: 58,
                  color: Color(0xFF9FC8F5),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: currentIndex == index
                    ? const Color(0xFF006FFD)
                    : const Color(0xFFD2D8E5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

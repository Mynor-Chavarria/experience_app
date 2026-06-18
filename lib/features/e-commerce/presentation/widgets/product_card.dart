import 'package:flutter/material.dart';

import '../../domain/entities/product_entity.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final ProductEntity product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 188,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: const Color(0xFFF1F3F8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 152,
                  width: double.infinity,
                  child: product.image.isEmpty
                      ? const _ProductImagePlaceholder()
                      : Image.network(
                          product.image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const _ProductImagePlaceholder(),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 28 / 2,
                          color: Color(0xFF2D2E33),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Q ${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 35 / 2,
                          color: Color(0xFF23242B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFD8E2F0),
      child: Center(
        child: Icon(Icons.image_outlined, size: 48, color: Color(0xFF9FC8F5)),
      ),
    );
  }
}

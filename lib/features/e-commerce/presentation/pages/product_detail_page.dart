import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/ecommerce_provider.dart';
import 'cart_page.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.product});

  static const routeName = '/products/detail';

  final ProductEntity product;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL'];
  final List<String> _colorNames = ['Black', 'Gray', 'Light Gray', 'White'];
  final List<Color> _colors = const [
    Color(0xFF1F2128),
    Color(0xFF6F727C),
    Color(0xFFB6B9C0),
    Color(0xFFCFD2DB),
  ];

  int _selectedImageIndex = 1;
  int _selectedSizeIndex = 1;
  int _selectedColorIndex = 2;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailImageHeader(
                imageUrl: product.image,
                selectedImageIndex: _selectedImageIndex,
                onCloseTap: () => Navigator.of(context).pop(),
                onDotTap: (index) {
                  setState(() {
                    _selectedImageIndex = index;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 36 / 2,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF24262D),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.favorite_border,
                            color: Color(0xFF3B3E47),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Q ${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 34 / 2,
                        color: Color(0xFF262932),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'The perfect T-shirt for when you want to feel comfortable but still stylish. Amazing for all occasions. Made of 100% cotton fabric in four colours. Its modern style gives a lighter look to the outfit. Perfect for the warmest days.',
                      style: TextStyle(
                        fontSize: 28 / 2,
                        color: Color(0xFF7B7E87),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Size',
                      style: TextStyle(
                        fontSize: 30 / 2,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF24262D),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: List.generate(
                        _sizes.length,
                        (index) => _PillOption(
                          label: _sizes[index],
                          selected: _selectedSizeIndex == index,
                          onTap: () {
                            setState(() {
                              _selectedSizeIndex = index;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Color',
                      style: TextStyle(
                        fontSize: 30 / 2,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF24262D),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: List.generate(
                        _colors.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _ColorOption(
                            color: _colors[index],
                            selected: _selectedColorIndex == index,
                            onTap: () {
                              setState(() {
                                _selectedColorIndex = index;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref
                              .read(cartProvider.notifier)
                              .addItem(
                                CartItemEntity(
                                  product: widget.product,
                                  quantity: 1,
                                  colorName: _colorNames[_selectedColorIndex],
                                  size: _sizes[_selectedSizeIndex],
                                ),
                              );
                          context.push(CartPage.routeName);
                        },
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Add to bag'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1674EA),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 30 / 2,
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
        ),
      ),
    );
  }
}

class _DetailImageHeader extends StatelessWidget {
  const _DetailImageHeader({
    required this.imageUrl,
    required this.selectedImageIndex,
    required this.onCloseTap,
    required this.onDotTap,
  });

  final String imageUrl;
  final int selectedImageIndex;
  final VoidCallback onCloseTap;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFDDE3ED),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onCloseTap,
              icon: const Icon(Icons.close, color: Color(0xFF343740)),
            ),
          ),
          const SizedBox(height: 58),
          SizedBox(
            width: double.infinity,
            height: 190,
            child: imageUrl.isEmpty
                ? const _DetailImagePlaceholder()
                : Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const _DetailImagePlaceholder(),
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => onDotTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: selectedImageIndex == index
                          ? const Color(0xFF1674EA)
                          : const Color(0xFFC3C9D6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailImagePlaceholder extends StatelessWidget {
  const _DetailImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: const Color(0xFFD7E5FA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.image_outlined,
          color: Color(0xFF8EB7F1),
          size: 30,
        ),
      ),
    );
  }
}

class _PillOption extends StatelessWidget {
  const _PillOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1674EA) : const Color(0xFFE8EDF5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 24 / 2,
            color: selected ? Colors.white : const Color(0xFF3B6AA9),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          if (selected)
            Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Color(0xFF1674EA),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 12, color: Colors.white),
            ),
        ],
      ),
    );
  }
}

import 'product_entity.dart';

class CartItemEntity {
  final ProductEntity product;
  final int quantity;
  final String colorName;
  final String size;

  const CartItemEntity({
    required this.product,
    required this.quantity,
    required this.colorName,
    required this.size,
  });

  CartItemEntity copyWith({
    ProductEntity? product,
    int? quantity,
    String? colorName,
    String? size,
  }) {
    return CartItemEntity(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      colorName: colorName ?? this.colorName,
      size: size ?? this.size,
    );
  }

  double get totalPrice => product.price * quantity;

  String get variant => '$colorName / $size';
}

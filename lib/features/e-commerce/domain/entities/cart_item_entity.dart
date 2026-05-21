import 'package:freezed_annotation/freezed_annotation.dart';

import 'product_entity.dart';

part 'cart_item_entity.freezed.dart';

@freezed
class CartItemEntity with _$CartItemEntity {
  const factory CartItemEntity({
    required ProductEntity product,
    required int quantity,
    required String colorName,
    required String size,
  }) = _CartItemEntity;

  const CartItemEntity._();

  double get totalPrice => product.price * quantity;

  String get variant => '$colorName / $size';
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_entity.freezed.dart';

@freezed
class ProductEntity with _$ProductEntity {
  const factory ProductEntity({
    required String id,
    required String name,
    required double price,
    @Default('') String image,
    @Default('') String categoryId,
    @Default('') String categoryName,
  }) = _ProductEntity;
}

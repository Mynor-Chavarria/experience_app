import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/product_entity.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.image = '',
    this.categoryId = '',
    this.categoryName = '',
  });

  final String id;
  final String name;
  final double price;
  final String image;
  final String categoryId;
  final String categoryName;

  factory ProductModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final category = data['category'] ?? data['categorie'];
    final categoryPath = category is DocumentReference ? category.path : '';

    return ProductModel(
      id: document.id,
      name: data['name'] as String? ?? '',
      price: _parsePrice(data['price']),
      image: data['image'] as String? ?? '',
      categoryId: categoryPath.split('/').last,
    );
  }

  static double _parsePrice(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

extension ProductModelX on ProductModel {
  ProductEntity toEntity() => ProductEntity(
    id: id,
    name: name,
    price: price,
    image: image,
    categoryId: categoryId,
    categoryName: categoryName,
  );
}

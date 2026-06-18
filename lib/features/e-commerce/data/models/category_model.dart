import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/category_entity.dart';

class CategoryModel {
  const CategoryModel({required this.id, required this.name});

  final String id;
  final String name;

  factory CategoryModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    return CategoryModel(id: document.id, name: data['name'] as String? ?? '');
  }
}

extension CategoryModelX on CategoryModel {
  CategoryEntity toEntity() => CategoryEntity(id: id, name: name);
}

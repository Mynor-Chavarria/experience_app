import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';

abstract class EcommerceFirestoreDatasource {
  Future<List<CategoryModel>> getCategories();
  Future<List<ProductModel>> getProducts({String? categoryId});
  Future<void> createCategory({required String name});
  Future<void> updateCategory({required String id, required String name});
  Future<void> deleteCategory(String id);
  String createProductId();
  Future<void> createProduct({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  });
  Future<void> updateProduct({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  });
  Future<void> deleteProduct(String id);
}

class EcommerceFirestoreDatasourceImpl implements EcommerceFirestoreDatasource {
  const EcommerceFirestoreDatasourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final snapshot = await firestore.collection('categories').get();

    return snapshot.docs.map(CategoryModel.fromFirestore).toList();
  }

  @override
  Future<List<ProductModel>> getProducts({String? categoryId}) async {
    final productsCollection = firestore.collection('products');

    if (categoryId == null) {
      final snapshot = await productsCollection.get();

      return snapshot.docs.map(ProductModel.fromFirestore).toList();
    }

    final categoryReference = firestore
        .collection('categories')
        .doc(categoryId);
    final categorySnapshot = await productsCollection
        .where('category', isEqualTo: categoryReference)
        .get();

    if (categorySnapshot.docs.isNotEmpty) {
      return categorySnapshot.docs.map(ProductModel.fromFirestore).toList();
    }

    final categorieSnapshot = await productsCollection
        .where('categorie', isEqualTo: categoryReference)
        .get();

    return categorieSnapshot.docs.map(ProductModel.fromFirestore).toList();
  }

  @override
  Future<void> createCategory({required String name}) {
    final currentDate = _formatDate(DateTime.now());

    return firestore.collection('categories').add({
      'name': name,
      'createdAt': currentDate,
      'updatedAt': currentDate,
    });
  }

  @override
  Future<void> updateCategory({required String id, required String name}) {
    return firestore.collection('categories').doc(id).update({
      'name': name,
      'updatedAt': _formatDate(DateTime.now()),
    });
  }

  @override
  Future<void> deleteCategory(String id) {
    return firestore.collection('categories').doc(id).delete();
  }

  @override
  String createProductId() => firestore.collection('products').doc().id;

  @override
  Future<void> createProduct({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  }) {
    final currentDate = _formatDate(DateTime.now());

    return firestore.collection('products').doc(id).set({
      'name': name,
      'price': price,
      'image': image,
      'category': firestore.collection('categories').doc(categoryId),
      'createdAt': currentDate,
      'updatedAt': currentDate,
    });
  }

  @override
  Future<void> updateProduct({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  }) {
    return firestore.collection('products').doc(id).update({
      'name': name,
      'price': price,
      'image': image,
      'category': firestore.collection('categories').doc(categoryId),
      'updatedAt': _formatDate(DateTime.now()),
    });
  }

  @override
  Future<void> deleteProduct(String id) {
    return firestore.collection('products').doc(id).delete();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}

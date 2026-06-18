import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';

abstract class EcommerceFirestoreDatasource {
  Future<List<CategoryModel>> getCategories();
  Future<List<ProductModel>> getProducts({String? categoryId});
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
}

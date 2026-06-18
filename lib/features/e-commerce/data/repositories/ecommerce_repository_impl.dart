import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/ecommerce_repository.dart';
import '../datasource/ecommerce_firestore_datasource.dart';
import '../datasource/ecommerce_local_datasource.dart';
import '../models/banner_model.dart';
import '../models/category_model.dart';

class EcommerceRepositoryImpl implements EcommerceRepository {
  final EcommerceLocalDatasource localDatasource;
  final EcommerceFirestoreDatasource firestoreDatasource;

  EcommerceRepositoryImpl({
    required this.localDatasource,
    required this.firestoreDatasource,
  });

  @override
  List<BannerEntity> getHomeBanners() => localDatasource
      .getHomeBanners()
      .map((model) => model.toEntity())
      .toList();

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final categories = await firestoreDatasource.getCategories();

    return categories.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<ProductEntity>> getProducts({String? categoryId}) async {
    final categories = await firestoreDatasource.getCategories();
    final products = await firestoreDatasource.getProducts(
      categoryId: categoryId,
    );
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };

    return products
        .map(
          (model) => ProductEntity(
            id: model.id,
            name: model.name,
            price: model.price,
            image: model.image,
            categoryId: model.categoryId,
            categoryName: categoryNames[model.categoryId] ?? '',
          ),
        )
        .toList();
  }

  @override
  Future<List<ProductEntity>> getPerfectForYouProducts() => getProducts();

  @override
  Future<List<ProductEntity>> getSummerProducts() => getProducts();

  @override
  int getCartCount() => localDatasource.getCartCount();
}

import '../entities/banner_entity.dart';
import '../entities/category_entity.dart';
import '../entities/product_entity.dart';

abstract class EcommerceRepository {
  List<BannerEntity> getHomeBanners();
  Future<List<CategoryEntity>> getCategories();
  Future<List<ProductEntity>> getProducts({String? categoryId});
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
  Future<List<ProductEntity>> getPerfectForYouProducts();
  Future<List<ProductEntity>> getSummerProducts();
  int getCartCount();
}

import '../entities/banner_entity.dart';
import '../entities/category_entity.dart';
import '../entities/product_entity.dart';

abstract class EcommerceRepository {
  List<BannerEntity> getHomeBanners();
  Future<List<CategoryEntity>> getCategories();
  Future<List<ProductEntity>> getProducts({String? categoryId});
  Future<List<ProductEntity>> getPerfectForYouProducts();
  Future<List<ProductEntity>> getSummerProducts();
  int getCartCount();
}

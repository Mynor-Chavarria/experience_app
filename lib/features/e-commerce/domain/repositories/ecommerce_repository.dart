import '../entities/banner_entity.dart';
import '../entities/product_entity.dart';

abstract class EcommerceRepository {
  List<BannerEntity> getHomeBanners();
  List<ProductEntity> getPerfectForYouProducts();
  List<ProductEntity> getSummerProducts();
  int getCartCount();
}

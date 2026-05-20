import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/ecommerce_repository.dart';
import '../datasource/ecommerce_local_datasource.dart';

class EcommerceRepositoryImpl implements EcommerceRepository {
  final EcommerceLocalDatasource datasource;

  EcommerceRepositoryImpl(this.datasource);

  @override
  List<BannerEntity> getHomeBanners() => datasource.getHomeBanners();

  @override
  List<ProductEntity> getPerfectForYouProducts() =>
      datasource.getPerfectForYouProducts();

  @override
  List<ProductEntity> getSummerProducts() => datasource.getSummerProducts();

  @override
  int getCartCount() => datasource.getCartCount();
}

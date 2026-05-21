import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/ecommerce_repository.dart';
import '../datasource/ecommerce_local_datasource.dart';
import '../models/banner_model.dart';
import '../models/product_model.dart';

class EcommerceRepositoryImpl implements EcommerceRepository {
  final EcommerceLocalDatasource datasource;

  EcommerceRepositoryImpl(this.datasource);

  @override
  List<BannerEntity> getHomeBanners() =>
    datasource.getHomeBanners().map((model) => model.toEntity()).toList();

  @override
  List<ProductEntity> getPerfectForYouProducts() =>
    datasource
      .getPerfectForYouProducts()
      .map((model) => model.toEntity())
      .toList();

  @override
  List<ProductEntity> getSummerProducts() =>
    datasource.getSummerProducts().map((model) => model.toEntity()).toList();

  @override
  int getCartCount() => datasource.getCartCount();
}

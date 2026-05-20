import '../models/banner_model.dart';
import '../models/product_model.dart';

abstract class EcommerceLocalDatasource {
  List<BannerModel> getHomeBanners();
  List<ProductModel> getPerfectForYouProducts();
  List<ProductModel> getSummerProducts();
  int getCartCount();
}

class EcommerceLocalDatasourceImpl implements EcommerceLocalDatasource {
  @override
  List<BannerModel> getHomeBanners() {
    return const [
      BannerModel(id: 'banner-1'),
      BannerModel(id: 'banner-2'),
      BannerModel(id: 'banner-3'),
      BannerModel(id: 'banner-4'),
      BannerModel(id: 'banner-5'),
    ];
  }

  @override
  List<ProductModel> getPerfectForYouProducts() {
    return const [
      ProductModel(id: 'p-1', name: 'Amazing T-shirt', price: 12.00),
      ProductModel(id: 'p-2', name: 'Faboulous Pants', price: 15.00),
      ProductModel(id: 'p-3', name: 'Urban Sneakers', price: 44.99),
    ];
  }

  @override
  List<ProductModel> getSummerProducts() {
    return const [
      ProductModel(id: 's-1', name: 'Beach Hat', price: 9.99),
      ProductModel(id: 's-2', name: 'Linen Shirt', price: 24.50),
      ProductModel(id: 's-3', name: 'Summer Shorts', price: 19.00),
    ];
  }

  @override
  int getCartCount() => 1;
}

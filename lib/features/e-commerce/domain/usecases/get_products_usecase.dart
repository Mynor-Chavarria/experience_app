import '../entities/product_entity.dart';
import '../repositories/ecommerce_repository.dart';

class GetProductsUsecase {
  const GetProductsUsecase(this.repository);

  final EcommerceRepository repository;

  Future<List<ProductEntity>> call({String? categoryId}) {
    return repository.getProducts(categoryId: categoryId);
  }
}

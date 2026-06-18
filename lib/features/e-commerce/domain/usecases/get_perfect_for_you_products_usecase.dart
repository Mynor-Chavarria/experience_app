import '../entities/product_entity.dart';
import '../repositories/ecommerce_repository.dart';

class GetPerfectForYouProductsUsecase {
  final EcommerceRepository repository;

  GetPerfectForYouProductsUsecase(this.repository);

  Future<List<ProductEntity>> call() => repository.getPerfectForYouProducts();
}

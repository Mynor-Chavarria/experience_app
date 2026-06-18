import '../entities/product_entity.dart';
import '../repositories/ecommerce_repository.dart';

class GetSummerProductsUsecase {
  final EcommerceRepository repository;

  GetSummerProductsUsecase(this.repository);

  Future<List<ProductEntity>> call() => repository.getSummerProducts();
}

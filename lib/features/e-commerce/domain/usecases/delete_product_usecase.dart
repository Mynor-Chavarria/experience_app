import '../repositories/ecommerce_repository.dart';

class DeleteProductUsecase {
  const DeleteProductUsecase(this.repository);

  final EcommerceRepository repository;

  Future<void> call(String id) {
    return repository.deleteProduct(id);
  }
}

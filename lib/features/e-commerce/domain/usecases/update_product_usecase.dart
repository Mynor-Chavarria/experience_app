import '../repositories/ecommerce_repository.dart';

class UpdateProductUsecase {
  const UpdateProductUsecase(this.repository);

  final EcommerceRepository repository;

  Future<void> call({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  }) {
    return repository.updateProduct(
      id: id,
      name: name,
      price: price,
      image: image,
      categoryId: categoryId,
    );
  }
}

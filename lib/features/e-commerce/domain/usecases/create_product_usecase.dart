import '../repositories/ecommerce_repository.dart';

class CreateProductUsecase {
  const CreateProductUsecase(this.repository);

  final EcommerceRepository repository;

  Future<void> call({
    required String name,
    required double price,
    required String image,
    required String categoryId,
  }) {
    return repository.createProduct(
      name: name,
      price: price,
      image: image,
      categoryId: categoryId,
    );
  }
}

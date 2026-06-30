import '../repositories/ecommerce_repository.dart';

class UpdateCategoryUsecase {
  const UpdateCategoryUsecase(this.repository);

  final EcommerceRepository repository;

  Future<void> call({required String id, required String name}) {
    return repository.updateCategory(id: id, name: name);
  }
}

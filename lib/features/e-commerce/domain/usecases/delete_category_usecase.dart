import '../repositories/ecommerce_repository.dart';

class DeleteCategoryUsecase {
  const DeleteCategoryUsecase(this.repository);

  final EcommerceRepository repository;

  Future<void> call(String id) {
    return repository.deleteCategory(id);
  }
}

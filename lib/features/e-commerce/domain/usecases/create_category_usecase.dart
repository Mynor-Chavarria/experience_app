import '../repositories/ecommerce_repository.dart';

class CreateCategoryUsecase {
  const CreateCategoryUsecase(this.repository);

  final EcommerceRepository repository;

  Future<void> call({required String name}) {
    return repository.createCategory(name: name);
  }
}

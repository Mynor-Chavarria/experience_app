import '../entities/category_entity.dart';
import '../repositories/ecommerce_repository.dart';

class GetCategoriesUsecase {
  const GetCategoriesUsecase(this.repository);

  final EcommerceRepository repository;

  Future<List<CategoryEntity>> call() => repository.getCategories();
}

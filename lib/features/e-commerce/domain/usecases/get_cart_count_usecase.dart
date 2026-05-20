import '../repositories/ecommerce_repository.dart';

class GetCartCountUsecase {
  final EcommerceRepository repository;

  GetCartCountUsecase(this.repository);

  int call() => repository.getCartCount();
}

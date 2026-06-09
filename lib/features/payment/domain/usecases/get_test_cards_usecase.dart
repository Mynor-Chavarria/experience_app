import '../entities/payment_card_entity.dart';
import '../repositories/payment_repository.dart';

class GetTestCardsUsecase {
  const GetTestCardsUsecase(this.repository);

  final PaymentRepository repository;

  Future<List<PaymentCardEntity>> call() => repository.getTestCards();
}

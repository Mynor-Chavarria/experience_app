import '../entities/payment_result_entity.dart';
import '../repositories/payment_repository.dart';

class ProcessPaymentUsecase {
  const ProcessPaymentUsecase(this.repository);

  final PaymentRepository repository;

  Future<PaymentResultEntity> call({
    required double amount,
    required String cardNumber,
    String currency = 'USD',
  }) {
    return repository.processPayment(
      amount: amount,
      cardNumber: cardNumber,
      currency: currency,
    );
  }
}

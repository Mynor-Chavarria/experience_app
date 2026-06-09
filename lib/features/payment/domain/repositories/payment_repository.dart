import '../entities/payment_card_entity.dart';
import '../entities/payment_result_entity.dart';

abstract class PaymentRepository {
  Future<List<PaymentCardEntity>> getTestCards();

  Future<PaymentResultEntity> processPayment({
    required double amount,
    required String cardNumber,
    String currency = 'USD',
  });
}

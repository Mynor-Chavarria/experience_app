import '../../domain/entities/payment_card_entity.dart';
import '../../domain/entities/payment_result_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_datasource.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this.datasource);

  final PaymentRemoteDatasource datasource;

  @override
  Future<List<PaymentCardEntity>> getTestCards() async {
    final cards = await datasource.getTestCards();
    return cards.map((card) => card.toEntity()).toList();
  }

  @override
  Future<PaymentResultEntity> processPayment({
    required double amount,
    required String cardNumber,
    String currency = 'USD',
  }) async {
    final result = await datasource.processPayment(
      amount: amount,
      cardNumber: cardNumber,
      currency: currency,
    );
    return result.toEntity();
  }
}

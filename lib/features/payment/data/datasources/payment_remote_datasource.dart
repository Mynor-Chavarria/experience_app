import 'package:dio/dio.dart';

import '../models/payment_card_model.dart';
import '../models/payment_result_model.dart';

abstract class PaymentRemoteDatasource {
  Future<List<PaymentCardModel>> getTestCards();

  Future<PaymentResultModel> processPayment({
    required double amount,
    required String cardNumber,
    String currency = 'USD',
  });
}

class PaymentRemoteDatasourceImpl implements PaymentRemoteDatasource {
  const PaymentRemoteDatasourceImpl(this.dio);

  static const processPaymentUrl =
      'https://processpayment-sfdkfoab2q-uc.a.run.app';
  static const testCardsUrl = 'https://testcards-sfdkfoab2q-uc.a.run.app';

  final Dio dio;

  @override
  Future<List<PaymentCardModel>> getTestCards() async {
    final response = await dio.get(testCardsUrl);
    final cards = _extractCardMaps(response.data);

    return cards
        .map((card) => PaymentCardModel.fromJson(card))
        .where((card) => card.cardNumber.isNotEmpty)
        .toList();
  }

  @override
  Future<PaymentResultModel> processPayment({
    required double amount,
    required String cardNumber,
    String currency = 'USD',
  }) async {
    final response = await dio.post(
      processPaymentUrl,
      data: {'amount': amount, 'cardNumber': cardNumber, 'currency': currency},
    );
    return PaymentResultModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  List<Map<String, dynamic>> _extractCardMaps(Object? data) {
    if (data is List) {
      return data.expand(_extractCardMaps).toList();
    }

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map.containsKey('cardNumber') || map.containsKey('number')) {
        return [map];
      }
      return map.values.expand(_extractCardMaps).toList();
    }

    return const [];
  }
}

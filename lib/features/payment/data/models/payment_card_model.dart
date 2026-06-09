import '../../domain/entities/payment_card_entity.dart';

class PaymentCardModel {
  const PaymentCardModel({
    required this.cardNumber,
    required this.holderName,
    required this.network,
    this.availableBalance,
  });

  final String cardNumber;
  final String holderName;
  final String network;
  final double? availableBalance;

  factory PaymentCardModel.fromJson(Map<String, dynamic> json) {
    final number = _readString(json, ['cardNumber', 'number']);
    return PaymentCardModel(
      cardNumber: number,
      holderName: _readString(json, ['holderName', 'holder', 'name']),
      network: _readString(json, ['network', 'brand']).isNotEmpty
          ? _readString(json, ['network', 'brand'])
          : _networkFromNumber(number),
      availableBalance:
          (json['availableBalance'] as num?)?.toDouble() ??
          (json['balance'] as num?)?.toDouble(),
    );
  }

  PaymentCardEntity toEntity() => PaymentCardEntity(
    cardNumber: cardNumber,
    holderName: holderName,
    network: network,
    availableBalance: availableBalance,
  );

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String) return value;
    }
    return '';
  }

  static String _networkFromNumber(String number) {
    if (number.startsWith('4')) return 'Visa';
    if (number.startsWith('5')) return 'Mastercard';
    return 'Credit Card';
  }
}

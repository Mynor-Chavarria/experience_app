class PaymentCardEntity {
  const PaymentCardEntity({
    required this.cardNumber,
    required this.holderName,
    required this.network,
    this.availableBalance,
  });

  final String cardNumber;
  final String holderName;
  final String network;
  final double? availableBalance;

  String get last4 => cardNumber.substring(cardNumber.length - 4);

  String get maskedNumber => 'xxxx xxxx xxxx $last4';
}

class SaleEntity {
  const SaleEntity({
    required this.customerId,
    required this.customerName,
    required this.customerEmail,
    required this.items,
    required this.total,
    required this.currency,
    required this.paymentStatus,
    required this.cardLast4,
    required this.paidAt,
    this.transactionId,
  });

  final String customerId;
  final String customerName;
  final String customerEmail;
  final List<SaleItemEntity> items;
  final double total;
  final String currency;
  final String paymentStatus;
  final String? transactionId;
  final String cardLast4;
  final DateTime paidAt;

  int get itemCount =>
      items.fold(0, (totalQuantity, item) => totalQuantity + item.quantity);

  String get documentId {
    final paymentId = transactionId?.trim();
    final value = paymentId == null || paymentId.isEmpty
        ? '${customerId}_${paidAt.toUtc().microsecondsSinceEpoch}'
        : paymentId;

    return value.replaceAll('/', '_');
  }
}

class SaleItemEntity {
  const SaleItemEntity({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.colorName,
    required this.size,
    this.image = '',
  });

  final String productId;
  final String name;
  final double unitPrice;
  final int quantity;
  final String colorName;
  final String size;
  final String image;

  double get subtotal => unitPrice * quantity;
}

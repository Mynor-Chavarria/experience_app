import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/sale_entity.dart';

class SaleModel {
  const SaleModel({required this.sale});

  final SaleEntity sale;

  Map<String, dynamic> toFirestore() {
    return {
      'customerId': sale.customerId,
      'customerEmail': sale.customerEmail,
      'customer': sale.customerName,
      'items': sale.items
          .map(
            (item) => {
              'productId': item.productId,
              'name': item.name,
              'image': item.image,
              'unitPrice': item.unitPrice,
              'quantity': item.quantity,
              'colorName': item.colorName,
              'size': item.size,
              'subtotal': item.subtotal,
            },
          )
          .toList(growable: false),
      'itemCount': sale.itemCount,
      'total': sale.total,
      'currency': sale.currency,
      'status': 'paid',
      'payment': {
        'status': sale.paymentStatus,
        'transactionId': sale.transactionId,
        'cardLast4': sale.cardLast4,
        'paidAt': Timestamp.fromDate(sale.paidAt),
      },
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

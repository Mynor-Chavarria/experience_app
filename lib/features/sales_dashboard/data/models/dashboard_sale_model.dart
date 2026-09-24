import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dashboard_sale_entity.dart';

class DashboardSaleModel {
  const DashboardSaleModel._();

  static DashboardSaleEntity fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final payment = data['payment'];
    final paymentData = payment is Map<String, dynamic>
        ? payment
        : <String, dynamic>{};

    return DashboardSaleEntity(
      id: document.id,
      customerName: _customerName(data['customer']),
      total: (data['total'] as num?)?.toDouble() ?? 0,
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      currency: data['currency']?.toString() ?? 'GTQ',
      createdAt:
          _dateFrom(data['createdAt']) ??
          _dateFrom(paymentData['paidAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static String _customerName(Object? customer) {
    if (customer is String && customer.trim().isNotEmpty) return customer;
    if (customer is DocumentReference) return customer.id;
    return 'Customer';
  }

  static DateTime? _dateFrom(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}

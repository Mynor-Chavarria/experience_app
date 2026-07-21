import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dashboard_sale_entity.dart';
import '../models/dashboard_sale_model.dart';

abstract class SalesDashboardFirestoreDatasource {
  Stream<List<DashboardSaleEntity>> watchSales({String? customerId});
}

class SalesDashboardFirestoreDatasourceImpl
    implements SalesDashboardFirestoreDatasource {
  const SalesDashboardFirestoreDatasourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Stream<List<DashboardSaleEntity>> watchSales({String? customerId}) {
    final sales = firestore.collection('sales');
    final trimmedCustomerId = customerId?.trim();
    final query = trimmedCustomerId == null || trimmedCustomerId.isEmpty
        ? sales.orderBy('createdAt', descending: true)
        : sales.where('customerId', isEqualTo: trimmedCustomerId);

    return query.snapshots().map((snapshot) {
      final mappedSales = snapshot.docs
          .map(DashboardSaleModel.fromFirestore)
          .toList(growable: false);

      if (trimmedCustomerId == null || trimmedCustomerId.isEmpty) {
        return mappedSales;
      }

      return [...mappedSales]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }
}

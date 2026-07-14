import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dashboard_sale_entity.dart';
import '../models/dashboard_sale_model.dart';

abstract class SalesDashboardFirestoreDatasource {
  Stream<List<DashboardSaleEntity>> watchSales();
}

class SalesDashboardFirestoreDatasourceImpl
    implements SalesDashboardFirestoreDatasource {
  const SalesDashboardFirestoreDatasourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Stream<List<DashboardSaleEntity>> watchSales() {
    return firestore
        .collection('sales')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(DashboardSaleModel.fromFirestore)
              .toList(growable: false),
        );
  }
}

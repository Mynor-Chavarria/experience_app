import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sale_model.dart';

abstract class SalesFirestoreDatasource {
  Future<void> saveSale(SaleModel sale);
}

class SalesFirestoreDatasourceImpl implements SalesFirestoreDatasource {
  const SalesFirestoreDatasourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<void> saveSale(SaleModel sale) {
    final sales = firestore.collection('sales');
    final document = sales.doc(sale.sale.documentId);

    return document.set(sale.toFirestore());
  }
}

import '../../domain/entities/sale_entity.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_firestore_datasource.dart';
import '../models/sale_model.dart';

class SalesRepositoryImpl implements SalesRepository {
  const SalesRepositoryImpl(this.datasource);

  final SalesFirestoreDatasource datasource;

  @override
  Future<void> saveSale(SaleEntity sale) {
    return datasource.saveSale(SaleModel(sale: sale));
  }
}

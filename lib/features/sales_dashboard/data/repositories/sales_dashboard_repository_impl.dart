import '../../domain/entities/dashboard_sale_entity.dart';
import '../../domain/repositories/sales_dashboard_repository.dart';
import '../datasources/sales_dashboard_firestore_datasource.dart';

class SalesDashboardRepositoryImpl implements SalesDashboardRepository {
  const SalesDashboardRepositoryImpl(this.datasource);

  final SalesDashboardFirestoreDatasource datasource;

  @override
  Stream<List<DashboardSaleEntity>> watchSales({String? customerId}) =>
      datasource.watchSales(customerId: customerId);
}

import '../entities/dashboard_sale_entity.dart';

abstract class SalesDashboardRepository {
  Stream<List<DashboardSaleEntity>> watchSales({String? customerId});
}

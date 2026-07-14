import '../entities/dashboard_sale_entity.dart';
import '../repositories/sales_dashboard_repository.dart';

class WatchSalesUsecase {
  const WatchSalesUsecase(this.repository);

  final SalesDashboardRepository repository;

  Stream<List<DashboardSaleEntity>> call() => repository.watchSales();
}

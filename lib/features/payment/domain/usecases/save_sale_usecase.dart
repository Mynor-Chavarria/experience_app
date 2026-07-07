import '../entities/sale_entity.dart';
import '../repositories/sales_repository.dart';

class SaveSaleUsecase {
  const SaveSaleUsecase(this.repository);

  final SalesRepository repository;

  Future<void> call(SaleEntity sale) => repository.saveSale(sale);
}

import '../entities/sale_entity.dart';

abstract class SalesRepository {
  Future<void> saveSale(SaleEntity sale);
}

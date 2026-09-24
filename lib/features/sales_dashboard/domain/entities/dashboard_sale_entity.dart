class DashboardSaleEntity {
  const DashboardSaleEntity({
    required this.id,
    required this.customerName,
    required this.total,
    required this.itemCount,
    required this.currency,
    required this.createdAt,
  });

  final String id;
  final String customerName;
  final double total;
  final int itemCount;
  final String currency;
  final DateTime createdAt;
}

class SalesDashboardSummary {
  const SalesDashboardSummary({required this.sales});

  final List<DashboardSaleEntity> sales;

  int get saleCount => sales.length;

  int get itemCount =>
      sales.fold(0, (totalItems, sale) => totalItems + sale.itemCount);

  double get revenue =>
      sales.fold(0, (totalRevenue, sale) => totalRevenue + sale.total);

  String get currency => sales.isEmpty ? 'GTQ' : sales.first.currency;
}

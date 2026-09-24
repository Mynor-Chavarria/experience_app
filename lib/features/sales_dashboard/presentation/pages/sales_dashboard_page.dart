import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../e-commerce/presentation/pages/admin_products_page.dart';
import '../../../e-commerce/presentation/pages/products_page.dart';
import '../../domain/entities/dashboard_sale_entity.dart';
import 'sale_detail_page.dart';
import '../providers/sales_dashboard_provider.dart';

class SalesDashboardPage extends ConsumerWidget {
  const SalesDashboardPage({super.key});

  static const routeName = '/sales';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.valueOrNull;

    if (authState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view the dashboard.')),
      );
    }

    final customerId = user.isAdmin ? null : user.id;
    final salesState = ref.watch(salesStreamProvider(customerId));
    final isAdmin = user.isAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.go(
            isAdmin ? AdminProductsPage.routeName : ProductsPage.routeName,
          ),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          isAdmin ? 'Sales' : 'My purchases',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: salesState.when(
        data: (sales) => _DashboardContent(sales: sales, isAdmin: isAdmin),
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
        error: (error, _) => _DashboardError(
          message: error.toString(),
          onRetry: () => ref.invalidate(salesStreamProvider(customerId)),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.sales, required this.isAdmin});

  final List<DashboardSaleEntity> sales;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final summary = SalesDashboardSummary(sales: sales);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _TotalCard(
          total: _money(summary.revenue, summary.currency),
          saleCount: summary.saleCount,
          itemCount: summary.itemCount,
          totalLabel: isAdmin ? 'Total revenue' : 'Total spent',
        ),
        const SizedBox(height: 24),
        Text(
          isAdmin ? 'Recent sales' : 'Recent purchases',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (sales.isEmpty)
          _EmptySales(isAdmin: isAdmin)
        else
          _SalesList(sales: sales.take(10).toList(growable: false)),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.total,
    required this.saleCount,
    required this.itemCount,
    required this.totalLabel,
  });

  final String total;
  final int saleCount;
  final int itemCount;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9E9EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            totalLabel,
            style: const TextStyle(color: Color(0xFF6D717A), fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            total,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SimpleMetric(label: 'Sales', value: '$saleCount'),
              ),
              Container(width: 1, height: 38, color: const Color(0xFFE9E9EC)),
              Expanded(
                child: _SimpleMetric(label: 'Items', value: '$itemCount'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SimpleMetric extends StatelessWidget {
  const _SimpleMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6D717A), fontSize: 13),
        ),
      ],
    );
  }
}

class _SalesList extends StatelessWidget {
  const _SalesList({required this.sales});

  final List<DashboardSaleEntity> sales;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9E9EC)),
      ),
      child: Column(
        children: [
          for (var index = 0; index < sales.length; index++) ...[
            if (index > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _SaleTile(sale: sales[index]),
          ],
        ],
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.sale});

  final DashboardSaleEntity sale;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => context.go(SaleDetailPage.location(sale.id)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(
        sale.customerName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${_dateTime(sale.createdAt)} · ${sale.itemCount} items',
        style: const TextStyle(color: Color(0xFF6D717A), fontSize: 12),
      ),
      trailing: Text(
        _money(sale.total, sale.currency),
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _EmptySales extends StatelessWidget {
  const _EmptySales({required this.isAdmin});

  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9E9EC)),
      ),
      child: Text(
        isAdmin ? 'No sales registered yet.' : 'You have no purchases yet.',
        style: const TextStyle(color: Color(0xFF6D717A)),
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load sales.',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6D717A)),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

String _money(double value, String currency) {
  final prefix = currency == 'GTQ' ? 'Q' : currency;
  return '$prefix ${value.toStringAsFixed(2)}';
}

String _dateTime(DateTime value) {
  if (value.millisecondsSinceEpoch == 0) return 'Date pending';
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(value.day)}/${twoDigits(value.month)}/${value.year} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
}

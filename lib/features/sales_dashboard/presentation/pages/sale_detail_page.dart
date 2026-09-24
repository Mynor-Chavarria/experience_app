import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/firebase/firebase_providers.dart';
import 'sales_dashboard_page.dart';

class SaleDetailPage extends ConsumerWidget {
  const SaleDetailPage({required this.saleId, super.key});

  static const routeName = '/sales/:saleId';

  final String saleId;

  static String location(String saleId) =>
      '/sales/${Uri.encodeComponent(saleId)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saleStream = ref
        .watch(firestoreProvider)
        .collection('sales')
        .doc(saleId)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => _goBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Purchase detail',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: saleStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _CenteredMessage(
                title: 'Could not load purchase.',
                message: snapshot.error.toString(),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2.4),
              );
            }

            final document = snapshot.data!;
            final data = document.data();
            if (!document.exists || data == null) {
              return const _CenteredMessage(
                title: 'Purchase not found.',
                message: 'This sale is no longer available.',
              );
            }

            return _SaleDetailContent(saleId: document.id, data: data);
          },
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }

    context.go(SalesDashboardPage.routeName);
  }
}

class _SaleDetailContent extends StatelessWidget {
  const _SaleDetailContent({required this.saleId, required this.data});

  final String saleId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final payment = _map(data['payment']);
    final items = _items(data['items']);
    final currency = data['currency']?.toString() ?? 'GTQ';
    final total = (data['total'] as num?)?.toDouble() ?? 0;
    final createdAt =
        _dateFrom(data['createdAt']) ?? _dateFrom(payment['paidAt']);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SummaryCard(
          saleId: saleId,
          total: _money(total, currency),
          status: data['status']?.toString() ?? 'paid',
          createdAt: createdAt,
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Customer',
          children: [
            _DetailRow(label: 'Name', value: _customerName(data['customer'])),
            _DetailRow(
              label: 'Email',
              value: data['customerEmail']?.toString() ?? 'No email',
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Payment',
          children: [
            _DetailRow(
              label: 'Transaction',
              value: payment['transactionId']?.toString() ?? saleId,
            ),
            _DetailRow(
              label: 'Card',
              value: '•••• ${payment['cardLast4']?.toString() ?? '----'}',
            ),
            _DetailRow(
              label: 'Status',
              value: payment['status']?.toString() ?? 'approved',
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Items',
          children: [
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No products were saved for this purchase.',
                  style: TextStyle(color: Color(0xFF6D717A)),
                ),
              )
            else
              for (final item in items)
                _SaleItemTile(item: item, currency: currency),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.saleId,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  final String saleId;
  final String total;
  final String status;
  final DateTime? createdAt;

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
            total,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            saleId,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF6D717A), fontSize: 13),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _StatusPill(label: status),
              const Spacer(),
              Text(
                _dateTime(createdAt),
                style: const TextStyle(color: Color(0xFF6D717A), fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9E9EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF6D717A), fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleItemTile extends StatelessWidget {
  const _SaleItemTile({required this.item, required this.currency});

  final _SaleItem item;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductThumbnail(imageUrl: item.imageUrl, quantity: item.quantity),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.colorName} / ${item.size}',
                  style: const TextStyle(
                    color: Color(0xFF6D717A),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _money(item.subtotal, currency),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({required this.imageUrl, required this.quantity});

  final String imageUrl;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 52,
            height: 52,
            color: const Color(0xFFEAF3FF),
            child: imageUrl.isEmpty
                ? const Icon(
                    Icons.image_outlined,
                    color: Color(0xFF9FC8F5),
                    size: 26,
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.image_outlined,
                      color: Color(0xFF9FC8F5),
                      size: 26,
                    ),
                  ),
          ),
        ),
        Positioned(
          right: -6,
          bottom: -6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF1674EA),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Text(
              '${quantity}x',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F8EF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF15803D),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6D717A)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaleItem {
  const _SaleItem({
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.colorName,
    required this.size,
    required this.subtotal,
  });

  final String name;
  final String imageUrl;
  final int quantity;
  final String colorName;
  final String size;
  final double subtotal;
}

List<_SaleItem> _items(Object? value) {
  if (value is! List) return const [];

  return value
      .whereType<Map>()
      .map((item) {
        return _SaleItem(
          name: item['name']?.toString() ?? 'Product',
          imageUrl: item['image']?.toString() ?? '',
          quantity: (item['quantity'] as num?)?.toInt() ?? 0,
          colorName: item['colorName']?.toString() ?? 'Color',
          size: item['size']?.toString() ?? 'Size',
          subtotal: (item['subtotal'] as num?)?.toDouble() ?? 0,
        );
      })
      .toList(growable: false);
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

String _customerName(Object? customer) {
  if (customer is String && customer.trim().isNotEmpty) return customer;
  if (customer is DocumentReference) return customer.id;
  return 'Customer';
}

DateTime? _dateFrom(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

String _money(double value, String currency) {
  final prefix = currency == 'GTQ' ? 'Q' : currency;
  return '$prefix ${value.toStringAsFixed(2)}';
}

String _dateTime(DateTime? value) {
  if (value == null || value.millisecondsSinceEpoch == 0) return 'Date pending';
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(value.day)}/${twoDigits(value.month)}/${value.year} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
}

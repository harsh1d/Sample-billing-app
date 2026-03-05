import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:billing_app/core/utils/formatters.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

class BillDetailPage extends StatelessWidget {
  final BillEntity bill;
  const BillDetailPage({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Print Receipt',
            onPressed: () => context.push('/printer', extra: bill),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Receipt header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'MY SHOP',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const Text('Tax Invoice', style: TextStyle(color: Colors.grey)),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Bill No:', style: TextStyle(color: Colors.grey)),
                        Text('#${bill.id.substring(0, 8).toUpperCase()}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Date:', style: TextStyle(color: Colors.grey)),
                        Text(AppFormatters.dateTime(bill.createdAt)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Items
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    const Divider(),
                    ...bill.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.productName,
                                        style: const TextStyle(fontWeight: FontWeight.w500)),
                                    Text(
                                      '${AppFormatters.currency(item.price)} x ${item.quantity}',
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormatters.currency(item.total),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        )),
                    const Divider(),
                    _SummaryRow('Subtotal', AppFormatters.currency(bill.subtotal)),
                    _SummaryRow('Tax (18%)', AppFormatters.currency(bill.taxAmount),
                        color: Colors.orange),
                    const SizedBox(height: 4),
                    _SummaryRow('TOTAL', AppFormatters.currency(bill.total),
                        bold: true, large: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // QR Code
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Scan to verify',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 180,
                      height: 180,
                      child: PrettyQrView.data(
                        data: 'BILL:${bill.id}|TOTAL:${bill.total}|DATE:${bill.createdAt.toIso8601String()}',
                        decoration: const PrettyQrDecoration(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/printer', extra: bill),
                icon: const Icon(Icons.print),
                label: const Text('Print Receipt'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool large;
  final Color? color;

  const _SummaryRow(this.label, this.value,
      {this.bold = false, this.large = false, this.color});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: large ? 16 : 14,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}

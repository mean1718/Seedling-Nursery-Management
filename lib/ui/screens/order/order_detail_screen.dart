import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../model/payment.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/amount_row.dart';
import '../../widgets/formatters.dart';
import '../../widgets/status.dart';
import '../payment/payment_form_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final NurseryService nurseryService;
  final CustomerOrder order;

  const OrderDetailScreen({
    super.key,
    required this.nurseryService,
    required this.order,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  String methodText(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.bankTransfer:
        return 'Bank/QR';
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Detail')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Card(
                    child: ListTile(
                      title: Text('${order.id}  ${order.customer.name}'),
                      subtitle: Text('Order date: ${formatDate(order.date)}'),
                      trailing: StatusBadge(paymentStatusNames[order.paymentStatus]!),
                    ),
                  ),
                  sectionTitle('Items'),
                  for (final detail in order.details)
                    Card(
                      child: ListTile(
                        title: Text(
                          '${detail.batch.seedlingType.name} '
                          '(${detail.batch.id}) x ${detail.quantity}',
                        ),
                        trailing: Text(formatRiel(detail.subtotal)),
                      ),
                    ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          AmountRow('Total', order.total),
                          AmountRow('Paid', order.paid),
                          AmountRow('Remaining balance', order.balance),
                        ],
                      ),
                    ),
                  ),
                  sectionTitle('Payments'),
                  if (order.payments.isEmpty) const Text('No payments yet.'),
                  for (final payment in order.payments)
                    Card(
                      child: ListTile(
                        title: Text(
                          '${formatDate(payment.date)}  '
                          '${methodText(payment.method)}',
                        ),
                        trailing: Text(formatRiel(payment.amount)),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                // Disabled when the order is fully paid
                onPressed: order.balance <= 0
                    ? null
                    : () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentFormScreen(
                              nurseryService: widget.nurseryService,
                              order: order,
                            ),
                          ),
                        );
                        setState(() {});
                      },
                child: const Text('Add Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title),
    );
  }
}
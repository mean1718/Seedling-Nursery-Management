import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../model/payment.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/formatters.dart';
import 'report_filter.dart';

class PaymentReportScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const PaymentReportScreen({super.key, required this.nurseryService});

  @override
  State<PaymentReportScreen> createState() => _PaymentReportScreenState();
}

class _PaymentReportScreenState extends State<PaymentReportScreen> {
  ReportFilter filter = const ReportFilter();

  Future<void> openFilter() async {
    final result = await openReportFilter(
      context,
      widget.nurseryService,
      filter,
      optionTitle: 'Payment method',
      options: const ['All', 'Cash', 'Bank/QR'],
    );

    if (result != null) setState(() => filter = result);
  }

  String methodName(Payment payment) =>
      payment.method == PaymentMethod.cash ? 'Cash' : 'Bank/QR';

  @override
  Widget build(BuildContext context) {
    final List<(CustomerOrder, Payment, double)> history = [];
    double totalPaid = 0;
    double balanceDue = 0;
    double cash = 0;
    double bank = 0;

    for (final order in widget.nurseryService.orders) {
      // Part of this order that is the chosen seedling type
      final part =
          order.total == 0 ? 0.0 : filter.amountOf(order) / order.total;
      if (part == 0) continue;

      balanceDue += order.balance * part;

      for (final payment in order.payments) {
        final method = methodName(payment);
        if (!filter.includes(payment.date)) continue;
        if (filter.option != 'All' && filter.option != method) continue;

        final amount = payment.amount * part;
        totalPaid += amount;
        if (method == 'Cash') {
          cash += amount;
        } else {
          bank += amount;
        }

        // Put the newest payment first
        int i = 0;
        while (i < history.length && history[i].$2.date.isAfter(payment.date)) {
          i++;
        }
        history.insert(i, (order, payment, amount));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Report'),
        actions: [filterButton(openFilter)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          filterInfo(filter,
              () => setState(() => filter = const ReportFilter())),
          Row(
            children: [
              summaryBox('Total paid', formatRiel(totalPaid)),
              const SizedBox(width: 12),
              summaryBox('Balance due (all time)', formatRiel(balanceDue)),
            ],
          ),
          const Text('Payments by method'),
          barRow('Cash', cash, totalPaid, formatRiel(cash)),
          barRow('Bank/QR', bank, totalPaid, formatRiel(bank)),
          const SizedBox(height: 24),
          const Text('Payment history'),
          if (history.isEmpty) const Text('No payments found.'),
          for (final (order, payment, amount) in history)
            Card(
              child: ListTile(
                title: Text(order.customer.name),
                subtitle: Text('${formatDate(payment.date)}  ${methodName(payment)}'),
                trailing: Text(formatRiel(amount)),
              ),
            ),
        ],
      ),
    );
  }
}
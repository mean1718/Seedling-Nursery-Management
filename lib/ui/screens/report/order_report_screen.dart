import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/formatters.dart';
import '../order/order_detail_screen.dart';
import '../../widgets/status.dart';
import 'report_filter.dart';

class OrderReportScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const OrderReportScreen({super.key, required this.nurseryService});

  @override
  State<OrderReportScreen> createState() => _OrderReportScreenState();
}

class _OrderReportScreenState extends State<OrderReportScreen> {
  ReportFilter filter = const ReportFilter();

  Future<void> openFilter() async {
    final result = await openReportFilter(
      context,
      widget.nurseryService,
      filter,
      optionTitle: 'Payment status',
      options: ['All', ...paymentStatusNames.values],
    );

    if (result != null) setState(() => filter = result);
  }

  Future<void> openOrder(CustomerOrder order) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailScreen(
          nurseryService: widget.nurseryService,
          order: order,
        ),
      ),
    );
    setState(() {}); // a payment may have been added
  }

  @override
  Widget build(BuildContext context) {
    final List<CustomerOrder> orders = [];

    for (final order in widget.nurseryService.orders) {
      if (!filter.includes(order.date) || filter.amountOf(order) == 0) continue;
      if (filter.option != 'All' &&
          filter.option != paymentStatusNames[order.paymentStatus]) {
        continue;
      }

      // Put the newest order date first
      int i = 0;
      while (i < orders.length && orders[i].date.isAfter(order.date)) {
        i++;
      }
      orders.insert(i, order);
    }

    double amount = 0;
    for (final order in orders) {
      amount += filter.amountOf(order);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Report'),
        actions: [filterButton(openFilter)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          filterInfo(filter,
              () => setState(() => filter = const ReportFilter())),
          Row(
            children: [
              summaryBox('Total orders', '${orders.length}'),
              const SizedBox(width: 12),
              summaryBox('Total amount', formatRiel(amount)),
            ],
          ),
          const Text('Orders by payment status'),
          for (final status in paymentStatusNames.keys) statusBar(status, orders),
          const SizedBox(height: 24),
          const Text('Recent orders'),
          if (orders.isEmpty) const Text('No orders found.'),
          for (final order in orders)
            Card(
              child: ListTile(
                title: Text('${order.id}  ${order.customer.name}'),
                subtitle: Text(
                  '${formatDate(order.date)}  Total: ${formatRiel(order.total)}',
                ),
                trailing: StatusBadge(paymentStatusNames[order.paymentStatus]!),
                onTap: () => openOrder(order),
              ),
            ),
        ],
      ),
    );
  }

  Widget statusBar(PaymentStatus status, List<CustomerOrder> orders) {
    final count =
        orders.where((order) => order.paymentStatus == status).length;

    return barRow(
      paymentStatusNames[status]!,
      count.toDouble(),
      orders.length.toDouble(),
      '$count orders',
    );
  }
}
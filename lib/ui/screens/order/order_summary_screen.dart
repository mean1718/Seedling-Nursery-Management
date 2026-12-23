import 'package:flutter/material.dart';

import '../../../model/customer.dart';
import '../../../model/customer_order.dart';
import '../../../model/order_detail.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/formatters.dart';

class OrderSummaryScreen extends StatefulWidget {
  final NurseryService nurseryService;
  final Customer customer;
  final List<OrderDetail> details;

  const OrderSummaryScreen({
    super.key,
    required this.nurseryService,
    required this.customer,
    required this.details,
  });

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  DateTime orderDate = DateTime.now(); // today if not changed
  String error = '';

  double getTotal() {
    double total = 0;

    for (OrderDetail detail in widget.details) {
      total += detail.subtotal;
    }

    return total;
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: orderDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date == null) return;

    // Keep the current time when the chosen day is today
    final now = DateTime.now();
    setState(() {
      orderDate = DateUtils.isSameDay(date, now) ? now : date;
    });
  }

  Future<void> confirmOrder() async {
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save order?'),
        content: Text(
          'Customer: ${widget.customer.name}\n'
          'Date: ${formatDate(orderDate)}\n'
          'Total: ${formatRiel(getTotal())}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (save != true || !mounted) return;

    final number = widget.nurseryService.orders.length + 1;

    final order = CustomerOrder(
      id: number.toString().padLeft(5, '0'),
      customer: widget.customer,
      date: orderDate,
      details: widget.details,
    );

    try {
      widget.nurseryService.addOrder(order);

      //  Summary, Add Item, New Order
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.pop();
      navigator.pop(order); // the order list will open it
    } catch (e) {
      setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Summary')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Card(
                    child: ListTile(
                      title: Text('Customer: ${widget.customer.name}'),
                      subtitle: Text('Order date: ${formatDate(orderDate)}'),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: chooseDate,
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          tableRow('Item', 'Qty', 'Price', 'Subtotal'),
                          const Divider(),
                          for (final detail in widget.details)
                            tableRow(
                              '${detail.batch.seedlingType.name} (${detail.batch.id})',
                              '${detail.quantity}',
                              formatRiel(detail.unitPrice),
                              formatRiel(detail.subtotal),
                            ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total'),
                              Text(formatRiel(getTotal())),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (error.isNotEmpty)
                    Text(error, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: confirmOrder,
                    child: const Text('Confirm Order'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget tableRow(String item, String quantity, String price, String subtotal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(item)),
          Expanded(child: Text(quantity, textAlign: TextAlign.right)),
          Expanded(flex: 2, child: Text(price, textAlign: TextAlign.right)),
          Expanded(flex: 2, child: Text(subtotal, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/filter_button.dart';
import '../../widgets/formatters.dart';
import '../../widgets/status.dart';
import 'new_order_screen.dart';
import 'order_detail_screen.dart';

class OrderListScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const OrderListScreen({super.key, required this.nurseryService});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  String searchText = '';
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final orders = widget.nurseryService.orders.where((order) {
      final matchesName = order.customer.name
          .toLowerCase()
          .contains(searchText.toLowerCase());
      final matchesFilter = selectedFilter == 'All' ||
          paymentStatusNames[order.paymentStatus] == selectedFilter;

      return matchesName && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Order List')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search customer...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => searchText = value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final filter in ['All', ...paymentStatusNames.values])
                  FilterButton(
                    label: filter,
                    isSelected: selectedFilter == filter,
                    onPressed: () => setState(() => selectedFilter = filter),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: orders.isEmpty
                  ? const Center(child: Text('No orders found'))
                  : ListView.builder(
                      itemCount: orders.length,
                      itemBuilder: (context, index) => orderCard(orders[index]),
                    ),
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final newOrder = await Navigator.push<CustomerOrder>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewOrderScreen(
                        nurseryService: widget.nurseryService,
                      ),
                    ),
                  );
                  setState(() {});

                  // Show the new order so a payment can be added
                  if (newOrder != null) openOrder(newOrder);
                },
                icon: const Icon(Icons.add),
                label: const Text('New Order'),
              ),
            ),
          ],
        ),
      ),
    );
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
    setState(() {});
  }

  Widget orderCard(CustomerOrder order) {
    return Card(
      child: ListTile(
        title: Text('${order.id}  ${order.customer.name}'),
        subtitle: Text(
          'Date: ${formatDate(order.date)}\n'
          'Total: ${formatRiel(order.total)}\n'
          'Paid: ${formatRiel(order.paid)}',
        ),
        isThreeLine: true,
        trailing: StatusBadge(paymentStatusNames[order.paymentStatus]!),
        onTap: () => openOrder(order),
      ),
    );
  }
}
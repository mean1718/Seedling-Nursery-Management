import 'package:flutter/material.dart';

import '../../../model/customer.dart';
import '../../../model/order_detail.dart';
import '../../../model/production_batch.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/formatters.dart';
import 'order_summary_screen.dart';

// One item row while the order is being filled in
class ItemInput {
  ProductionBatch? batch;
  final controller = TextEditingController(text: '1');

  int get quantity => int.tryParse(controller.text) ?? 0;
  double get price => batch?.seedlingType.price ?? 0;
  double get subtotal => quantity * price;
}

class AddItemScreen extends StatefulWidget {
  final NurseryService nurseryService;
  final Customer customer;

  const AddItemScreen({
    super.key,
    required this.nurseryService,
    required this.customer,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final List<ItemInput> items = [ItemInput()];
  String error = '';

  @override
  void dispose() {
    for (final item in items) {
      item.controller.dispose();
    }
    super.dispose();
  }

  // Ready batches with stock and a price
  List<ProductionBatch> get orderableBatches => widget.nurseryService
      .filterBatchesByStatus(BatchStatus.ready)
      .where((batch) =>
          batch.availableQuantity > 0 &&
          batch.seedlingType.price != null)
      .toList();

  void changeQuantity(ItemInput item, int change) {
    final quantity = item.quantity + change;
    if (quantity < 1) return;

    setState(() => item.controller.text = '$quantity');
  }

  void removeItem(ItemInput item) {
    setState(() => items.remove(item));
    // Dispose after the text field has left the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      item.controller.dispose();
    });
  }

  void reviewOrder() {
    final details = <OrderDetail>[];

    for (final item in items) {
      final batch = item.batch;

      if (batch == null) {
        setState(() => error = 'Please select a batch for every item.');
        return;
      }
      if (item.quantity <= 0 || item.quantity > batch.availableQuantity) {
        setState(() => error =
            'Quantity for ${batch.id} must be 1 to ${batch.availableQuantity}.');
        return;
      }

      details.add(OrderDetail(
        batch: batch,
        quantity: item.quantity,
        unitPrice: item.price,
      ));
    }

    setState(() => error = '');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderSummaryScreen(
          nurseryService: widget.nurseryService,
          customer: widget.customer,
          details: details,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Text('Customer: ${widget.customer.name}'),
                  const SizedBox(height: 12),
                  for (int i = 0; i < items.length; i++) itemCard(items[i], i),
                  OutlinedButton.icon(
                    onPressed: items.length < orderableBatches.length
                        ? () => setState(() => items.add(ItemInput()))
                        : null,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Other Item'),
                  ),
                  if (orderableBatches.isEmpty)
                    const Text(
                      'No batch to order. Go to Batch and approve one first.',
                    ),
                  if (error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        error,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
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
                    onPressed: reviewOrder,
                    child: const Text('Review Order'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget itemCard(ItemInput item, int index) {
    // Hide batches already chosen in other items
    final batches = orderableBatches
        .where((batch) =>
            batch == item.batch || items.every((other) => other.batch != batch))
        .toList();

    return Card(
      key: ObjectKey(item),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text('Item ${index + 1}')),
                if (items.length > 1)
                  TextButton(
                    onPressed: () => removeItem(item),
                    child: const Text('Remove'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<ProductionBatch>(
              initialValue: item.batch,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Batch'),
              items: [
                for (final batch in batches)
                  DropdownMenuItem(
                    value: batch,
                    child: Text('${batch.id} - ${batch.seedlingType.name}'),
                  ),
              ],
              onChanged: (value) => setState(() => item.batch = value),
            ),
            const SizedBox(height: 8),
            Text('Available stock: ${item.batch?.availableQuantity ?? '-'}'),
            const SizedBox(height: 12),
            const Text('Quantity'),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: () => changeQuantity(item, -1),
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: TextField(
                    controller: item.controller,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  onPressed: () => changeQuantity(item, 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Unit price: ${formatRiel(item.price)}'),
            Text('Subtotal: ${formatRiel(item.subtotal)}'),
          ],
        ),
      ),
    );
  }
}
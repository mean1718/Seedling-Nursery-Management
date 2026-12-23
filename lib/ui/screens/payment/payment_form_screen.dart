import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../model/payment.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/amount_row.dart';
import '../../widgets/formatters.dart';

class PaymentFormScreen extends StatefulWidget {
  final NurseryService nurseryService;
  final CustomerOrder order;

  const PaymentFormScreen({
    super.key,
    required this.nurseryService,
    required this.order,
  });

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final amountController = TextEditingController();
  PaymentMethod selectedMethod = PaymentMethod.cash;
  DateTime? selectedDate;
  String error = '';

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      // A payment cannot be made before the order date
      firstDate: DateUtils.dateOnly(widget.order.date),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  // Unique ID: count the payments of all orders
  String createPaymentId() {
    int number = 1;

    for (CustomerOrder order in widget.nurseryService.orders) {
      number += order.payments.length;
    }

    return 'P${number.toString().padLeft(3, '0')}';
  }

  void savePayment() {
    final amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      setState(() => error = 'Please enter an amount greater than zero.');
      return;
    }

    if (amount > widget.order.balance) {
      setState(() => error = 'Amount cannot be more than the balance.');
      return;
    }

    final date = selectedDate;

    if (date == null) {
      setState(() => error = 'Please select a payment date.');
      return;
    }

    widget.nurseryService.addPayment(
      widget.order.id,
      Payment(
        id: createPaymentId(),
        amount: amount,
        date: date,
        method: selectedMethod,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Form')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order ${order.id}  ${order.customer.name}'),
                          const SizedBox(height: 8),
                          AmountRow('Total', order.total),
                          AmountRow('Paid', order.paid),
                          AmountRow('Remaining balance', order.balance),
                        ],
                      ),
                    ),
                  ),
                  const Text('Amount'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Enter amount',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Payment method'),
                  methodTile(PaymentMethod.cash, 'Cash'),
                  methodTile(PaymentMethod.bankTransfer, 'Bank/QR'),
                  const SizedBox(height: 16),
                  const Text('Payment date'),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: chooseDate,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedDate == null
                              ? 'Select date'
                              : formatDate(selectedDate!),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                  if (error.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(12),
                      ),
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
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: savePayment,
                    child: const Text('Save Payment'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget methodTile(PaymentMethod method, String label) {
    return ListTile(
      leading: Icon(
        selectedMethod == method
            ? Icons.radio_button_checked
            : Icons.radio_button_off,
        color: Colors.green,
      ),
      title: Text(label),
      onTap: () => setState(() => selectedMethod = method),
    );
  }
}
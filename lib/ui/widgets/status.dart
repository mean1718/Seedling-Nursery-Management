import 'package:flutter/material.dart';

import '../../model/customer_order.dart';
import '../../model/production_batch.dart';
import 'app_theme.dart';

const paymentStatusNames = {
  PaymentStatus.partiallyPaid: 'Partial',
  PaymentStatus.paid: 'Paid',
};

String batchStatusName(ProductionBatch batch) {
  if (batch.status == BatchStatus.growing) return 'Growing';
  return batch.availableQuantity == 0 ? 'Sold out' : 'Ready';
}

class StatusBadge extends StatelessWidget {
  final String name;

  const StatusBadge(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.12),
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: Colors.green,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
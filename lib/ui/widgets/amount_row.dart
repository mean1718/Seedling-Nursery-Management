import 'package:flutter/material.dart';

import 'formatters.dart';

class AmountRow extends StatelessWidget {
  final String label;
  final double amount;

  const AmountRow(this.label, this.amount, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(formatRiel(amount))],
      ),
    );
  }
}
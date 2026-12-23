import 'package:flutter/material.dart';

import '../../../service/nursery_service.dart';
import '../../widgets/status.dart';
import 'report_filter.dart';

class ProductReportScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const ProductReportScreen({super.key, required this.nurseryService});

  @override
  State<ProductReportScreen> createState() => _ProductReportScreenState();
}

class _ProductReportScreenState extends State<ProductReportScreen> {
  ReportFilter filter = const ReportFilter();

  Future<void> openFilter() async {
    final result = await openReportFilter(
      context,
      widget.nurseryService,
      filter,
    );

    if (result != null) setState(() => filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.nurseryService;
    final Map<String, int> sold = {
      for (final type in service.seedlingTypes)
        if (filter.hasType(type.name)) type.name: 0,
    };

    final batches = service.batches;
    int totalSold = 0;

    for (final order in service.orders) {
      for (final detail in order.details) {
        final name = detail.batch.seedlingType.name;
        if (!filter.includes(order.date) || !sold.containsKey(name)) continue;

        sold[name] = sold[name]! + detail.quantity;
        totalSold += detail.quantity;
      }
    }

    int inStock = 0;
    for (final batch in batches) {
      if (filter.hasType(batch.seedlingType.name)) inStock += batch.availableQuantity;
    }

    // Put the best seller first
    final ranked = <String>[];
    for (final name in sold.keys) {
      int i = 0;
      while (i < ranked.length && sold[ranked[i]]! >= sold[name]!) {
        i++;
      }
      ranked.insert(i, name);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Report'),
        actions: [filterButton(openFilter)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          filterInfo(filter,
              () => setState(() => filter = const ReportFilter())),
          Row(
            children: [
              summaryBox('Seedlings sold', '$totalSold'),
              const SizedBox(width: 12),
              summaryBox('In stock', '$inStock'),
            ],
          ),
          const Text('Top selling seedlings'),
          for (int i = 0; i < ranked.length; i++)
            barRow(
              '${i + 1}. ${ranked[i]}',
              sold[ranked[i]]!.toDouble(),
              totalSold.toDouble(),
              '${sold[ranked[i]]}',
            ),
          const SizedBox(height: 24),
          const Text('Stock by batch'),
          tableRow('Batch', 'Seedling', const Text('Status'), 'In stock'),
          const Divider(),
          for (final batch in batches)
            if (filter.hasType(batch.seedlingType.name))
              tableRow(
                batch.id,
                batch.seedlingType.name,
                StatusBadge(batchStatusName(batch)),
                '${batch.availableQuantity}',
              ),
        ],
      ),
    );
  }

  Widget tableRow(String batch, String name, Widget status, String stock) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(batch)),
          Expanded(child: Text(name)),
          Expanded(child: Center(child: status)),
          Expanded(child: Text(stock, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
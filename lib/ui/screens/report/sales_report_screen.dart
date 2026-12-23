import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/formatters.dart';
import 'report_filter.dart';

class SalesReportScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const SalesReportScreen({super.key, required this.nurseryService});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  ReportFilter filter = const ReportFilter();

  Future<void> openFilter() async {
    final result = await openReportFilter(
      context,
      widget.nurseryService,
      filter,
    );

    if (result != null) setState(() => filter = result);
  }

  String get chartTitle {
    if (filter.period == 'Today') return 'Sales by time';
    if (filter.period == 'This month') return 'Sales by week';
    return 'Sales by day';
  }

  // The bars that always show, even when a bar has no sales
  List<String> get chartLabels {
    if (filter.period == 'Today') {
      // 8 bars, one for every 3 hours
      return ['0h', '3h', '6h', '9h', '12h', '15h', '18h', '21h'];
    }
    if (filter.period == 'This week') {
      // 7 bars
      return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    }
    if (filter.period == 'This month') {
      return ['W1', 'W2', 'W3', 'W4']; // 4 bars
    }
    return []; // Custom: only days that have sales
  }

  // Which bar an order belongs to
  String chartLabel(DateTime date) {
    if (filter.period == 'Today') return chartLabels[date.hour ~/ 3];
    if (filter.period == 'This week') return chartLabels[date.weekday - 1];
    if (filter.period == 'This month') {
      int week = (date.day - 1) ~/ 7;
      if (week > 3) week = 3; // days 29-31 go in week 4
      return chartLabels[week];
    }
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    double total = 0;
    int orderCount = 0;
    final Map<String, double> byTime = {
      for (final label in chartLabels) label: 0,
    };
    final Map<String, double> byType = {
      for (final type in widget.nurseryService.seedlingTypes)
        if (filter.hasType(type.name)) type.name: 0,
    };

    // Oldest date first, so the chart reads left to right
    final List<CustomerOrder> orders = [];
    for (final order in widget.nurseryService.orders) {
      int i = 0;
      while (i < orders.length && !orders[i].date.isAfter(order.date)) {
        i++;
      }
      orders.insert(i, order);
    }

    for (final order in orders) {
      if (!filter.includes(order.date)) continue;
      bool counted = false;

      for (final detail in order.details) {
        final name = detail.batch.seedlingType.name;
        if (!byType.containsKey(name)) continue;

        final label = chartLabel(order.date);
        byTime[label] = (byTime[label] ?? 0) + detail.subtotal;
        byType[name] = byType[name]! + detail.subtotal;
        total += detail.subtotal;
        counted = true;
      }

      if (counted) orderCount++;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Report'),
        actions: [filterButton(openFilter)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          filterInfo(filter,
              () => setState(() => filter = const ReportFilter())),
          Row(
            children: [
              summaryBox('Total sales', formatRiel(total)),
              const SizedBox(width: 12),
              summaryBox('Total orders', '$orderCount'),
            ],
          ),
          Text(chartTitle),
          if (total == 0) const Text('No sales in this period.'),
          const SizedBox(height: 8),
          if (byTime.isNotEmpty) columnChart(byTime),
          const SizedBox(height: 24),
          const Text('Sales by seedling type'),
          for (final entry in byType.entries)
            barRow(entry.key, entry.value, total, formatRiel(entry.value)),
        ],
      ),
    );
  }

  // Upright bars. Today, week and month fit the screen.
  // Custom scrolls sideways because it can have many days.
  Widget columnChart(Map<String, double> data) {
    double highest = 0;
    for (final value in data.values) {
      if (value > highest) highest = value;
    }

    Widget bar(String label, double value) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 24,
            // a small line when there are no sales
            height: value == 0 ? 2 : 110 * value / highest,
            color: value == 0 ? borderColor : Colors.green,
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
    }

    return SizedBox(
      height: 150,
      child: filter.period == 'Custom'
          ? ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final entry in data.entries)
                  SizedBox(width: 56, child: bar(entry.key, entry.value)),
              ],
            )
          : Row(
              children: [
                for (final entry in data.entries)
                  Expanded(child: bar(entry.key, entry.value)),
              ],
            ),
    );
  }
}
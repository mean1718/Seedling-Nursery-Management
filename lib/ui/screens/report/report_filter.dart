import 'package:flutter/material.dart';

import '../../../model/customer_order.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/formatters.dart';

const periods = ['Today', 'This week', 'This month', 'Custom'];

// What the user chose on the filter screen
class ReportFilter {
  final String period;
  final DateTime? from;
  final DateTime? to;
  final String type; // seedling type
  final String option; // payment status or payment method

  const ReportFilter({
    this.period = 'Today',
    this.from,
    this.to,
    this.type = 'All',
    this.option = 'All',
  });

  bool hasType(String name) => type == 'All' || type == name;

  // Money in this order that belongs to the chosen seedling type
  double amountOf(CustomerOrder order) {
    double sum = 0;
    for (final detail in order.details) {
      if (hasType(detail.batch.seedlingType.name)) sum += detail.subtotal;
    }
    return sum;
  }

  bool includes(DateTime date) {
    final now = DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);

    if (period == 'Today') return day == today;
    if (period == 'This week') {
      final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
      return !day.isBefore(monday) && !day.isAfter(today);
    }
    if (period == 'This month') {
      return date.year == now.year && date.month == now.month;
    }
    return !day.isBefore(from!) && !day.isAfter(to!);
  }

  String get periodText {
    if (period != 'Custom') return period;
    return '${formatDate(from!)} - ${formatDate(to!)}';
  }
}

// The top part of every report: what is filtered, and Clear
Widget filterInfo(ReportFilter filter, VoidCallback onClear) {
  final parts = [
    'Seedling: ${filter.type}',
    if (filter.option != 'All') filter.option,
    filter.periodText,
  ];

  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Expanded(child: Text(parts.join(', '))),
        TextButton(onPressed: onClear, child: const Text('Clear')),
      ],
    ),
  );
}

Future<ReportFilter?> openReportFilter(
  BuildContext context,
  NurseryService service,
  ReportFilter filter, {
  String? optionTitle,
  List<String> options = const [],
}) {
  return Navigator.push<ReportFilter>(
    context,
    MaterialPageRoute(
      builder: (context) => ReportFilterScreen(
        filter: filter,
        types: ['All', for (final type in service.seedlingTypes) type.name],
        optionTitle: optionTitle,
        options: options,
      ),
    ),
  );
}

Widget filterButton(VoidCallback onPressed) {
  return TextButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.filter_list, color: Colors.white),
    label: const Text('Filter', style: TextStyle(color: Colors.white)),
  );
}

Widget summaryBox(String label, String value) {
  return Expanded(
    child: Card(
      child: ListTile(title: Text(label), subtitle: Text(value)),
    ),
  );
}

// One horizontal bar: name, bar, value
Widget barRow(
  String label,
  double value,
  double total,
  String text,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        SizedBox(width: 100, child: Text(label)),
        Expanded(
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : value / total,
            minHeight: 10,
            color: Colors.green,
            backgroundColor: Colors.green.withValues(alpha: 0.15),
            borderRadius: borderRadius,
          ),
        ),
        const SizedBox(width: 8),
        Text(text),
      ],
    ),
  );
}

class ReportFilterScreen extends StatefulWidget {
  final ReportFilter filter;
  final List<String> types;
  final String? optionTitle;
  final List<String> options;

  const ReportFilterScreen({
    super.key,
    required this.filter,
    required this.types,
    this.optionTitle,
    this.options = const [],
  });

  @override
  State<ReportFilterScreen> createState() => _ReportFilterScreenState();
}

class _ReportFilterScreenState extends State<ReportFilterScreen> {
  late String period = widget.filter.period;
  late String type = widget.filter.type;
  late String option = widget.filter.option;
  late DateTime? from = widget.filter.from;
  late DateTime? to = widget.filter.to;
  String error = '';

  Future<void> chooseDate(bool isFrom) async {
    final date = await showDatePicker(
      context: context,
      initialDate: (isFrom ? from : to) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    setState(() {
      if (isFrom) {
        from = date;
      } else {
        to = date;
      }
    });
  }

  void apply() {
    if (period == 'Custom') {
      if (from == null || to == null) {
        setState(() => error = 'Please select both dates.');
        return;
      }
      if (from!.isAfter(to!)) {
        setState(() => error = 'From date must be before To date.');
        return;
      }
    }

    Navigator.pop(
      context,
      ReportFilter(
        period: period,
        from: from,
        to: to,
        type: type,
        option: option,
      ),
    );
  }

  Widget chips(
    List<String> values,
    String selected,
    void Function(String) onSelected,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(value),
            selected: selected == value,
            showCheckmark: false, // no tick icon
            selectedColor: Colors.green,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected == value ? Colors.white : Colors.green,
            ),
            side: BorderSide(
              color: selected == value ? Colors.green : borderColor,
            ),
            onSelected: (_) => setState(() => onSelected(value)),
          ),
      ],
    );
  }

  Widget dateButton(String label, DateTime? date, bool isFrom) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          OutlinedButton(
            onPressed: () => chooseDate(isFrom),
            child: Text(date == null ? 'Select date' : formatDate(date)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Filter')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Period', style: titleStyle),
          const SizedBox(height: 8),
          chips(periods, period, (value) => period = value),
          if (period == 'Custom') ...[
            const SizedBox(height: 16),
            Row(
              children: [
                dateButton('From date', from, true),
                const SizedBox(width: 12),
                dateButton('To date', to, false),
              ],
            ),
          ],
          if (error.isNotEmpty)
            Text(error, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 24),
          const Text('Seedling type', style: titleStyle),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: ValueKey(type), // redraws the box after Reset
            initialValue: type,
            isExpanded: true,
            borderRadius: borderRadius,
            items: [
              for (final value in widget.types)
                DropdownMenuItem(
                  value: value,
                  child: Text(value == 'All' ? 'All seedling types' : value),
                ),
            ],
            onChanged: (value) => setState(() => type = value!),
          ),
          if (widget.optionTitle != null) ...[
            const SizedBox(height: 24),
            Text(widget.optionTitle!, style: titleStyle),
            const SizedBox(height: 8),
            chips(widget.options, option, (value) => option = value),
          ],
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    period = 'Today';
                    type = 'All';
                    option = 'All';
                    from = null;
                    to = null;
                    error = '';
                  }),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: apply,
                  child: const Text('Apply filter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../../../service/nursery_service.dart';
import 'order_report_screen.dart';
import 'payment_report_screen.dart';
import 'product_report_screen.dart';
import 'sales_report_screen.dart';

class ReportScreen extends StatelessWidget {
  final NurseryService nurseryService;

  const ReportScreen({super.key, required this.nurseryService});

  @override
  Widget build(BuildContext context) {
    Widget menu(String title, String subtitle, Widget screen) {
      return Card(
        child: ListTile(
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Report')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              title: Text('Seedling Nursery Overview'),
              trailing: Icon(Icons.eco, color: Colors.green),
            ),
          ),
          menu('Sales Report', 'Sales overview and graph',
              SalesReportScreen(nurseryService: nurseryService)),
          menu('Product Report', 'Top selling and stock',
              ProductReportScreen(nurseryService: nurseryService)),
          menu('Order Report', 'Orders and status',
              OrderReportScreen(nurseryService: nurseryService)),
          menu('Payment Report', 'Payment status and history',
              PaymentReportScreen(nurseryService: nurseryService)),
        ],
      ),
    );
  }
}
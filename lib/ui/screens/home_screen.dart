import 'package:flutter/material.dart';

import '../../service/nursery_service.dart';
import 'batch/batch_list_screen.dart';
import 'order/order_list_screen.dart';
import 'report/report_screen.dart';

class HomeScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const HomeScreen({super.key, required this.nurseryService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [
        BatchListScreen(nurseryService: widget.nurseryService),
        OrderListScreen(nurseryService: widget.nurseryService),
        ReportScreen(nurseryService: widget.nurseryService),
      ][selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grass), label: 'Batch'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Order'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Report'),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

import 'data/sample_data.dart';
import 'service/nursery_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/widgets/app_theme.dart';

void main() {
  runApp(SeedlingNurseryApp(nurseryService: createNurseryService()));
}

class SeedlingNurseryApp extends StatelessWidget {
  final NurseryService nurseryService;

  const SeedlingNurseryApp({super.key, required this.nurseryService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seedling Nursery Management',
      theme: buildAppTheme(),
      home: HomeScreen(nurseryService: nurseryService),
    );
  }
}
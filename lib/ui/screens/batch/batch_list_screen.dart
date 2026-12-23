import 'package:flutter/material.dart';

import '../../../model/production_batch.dart';
import '../../../service/nursery_service.dart';
import 'batch_form_screen.dart';
import 'batch_detail_screen.dart';
import '../../widgets/filter_button.dart';
import '../../widgets/formatters.dart';
import '../../widgets/status.dart';

class BatchListScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const BatchListScreen({
    super.key,
    required this.nurseryService,
  });

  @override
  State<BatchListScreen> createState() => _BatchListScreenState();
}

class _BatchListScreenState extends State<BatchListScreen> {
  String searchText = '';
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    List<ProductionBatch> batches = [];

    // Search batches
    if (searchText.isEmpty) {
      batches = widget.nurseryService.getAllBatches();
    } else {
      batches = widget.nurseryService.searchBatches(searchText);
    }

    // Filter batches
    List<ProductionBatch> filteredBatches = [];

    for (ProductionBatch batch in batches) {
      if (selectedFilter == 'All' ||
          selectedFilter == batchStatusName(batch)) {
        filteredBatches.add(batch);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Production Batches'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Search batch...',
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                FilterButton(
                  label: 'All',
                  isSelected: selectedFilter == 'All',
                  onPressed: () => setState(() => selectedFilter = 'All'),
                ),
                FilterButton(
                  label: 'Growing',
                  isSelected: selectedFilter == 'Growing',
                  onPressed: () => setState(() => selectedFilter = 'Growing'),
                ),
                FilterButton(
                  label: 'Ready',
                  isSelected: selectedFilter == 'Ready',
                  onPressed: () => setState(() => selectedFilter = 'Ready'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: filteredBatches.isEmpty
                  ? const Center(
                      child: Text('No batches found'),
                    )
                  : ListView.builder(
                      itemCount: filteredBatches.length,
                      itemBuilder: (context, index) {
                        ProductionBatch batch =
                            filteredBatches[index];

                        String date = formatDate(batch.readyDate);

                        String subtitle =
                            'ID: ${batch.id}\n'
                            'Quantity: ${batch.quantity}, available: ${batch.availableQuantity}\n'
                            'Expected: $date';

                        if (batch.seedlingType.price != null) {
                          subtitle +=
                              '\nPrice: ${formatPrice(batch.seedlingType)}';
                        }

                        return Card(
                          child: ListTile(
                            title: Text(
                              batch.seedlingType.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(subtitle),
                            trailing: StatusBadge(batchStatusName(batch)),
                            isThreeLine: true,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      BatchDetailScreen(
                                    nurseryService:
                                        widget.nurseryService,
                                    batch: batch,
                                  ),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                        );
                      },
                    ),
            ),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BatchFormScreen(
                        nurseryService: widget.nurseryService,
                      ),
                    ),
                  );
                  setState(() {});
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Batch'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
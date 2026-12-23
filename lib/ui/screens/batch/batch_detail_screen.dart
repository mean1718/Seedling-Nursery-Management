import 'package:flutter/material.dart';

import '../../../model/production_batch.dart';
import '../../../model/growth_record.dart';
import '../../../service/nursery_service.dart';
import 'batch_form_screen.dart';
import '../../widgets/formatters.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/status.dart';

class BatchDetailScreen extends StatefulWidget {
  final NurseryService nurseryService;
  final ProductionBatch batch;

  const BatchDetailScreen({
    super.key,
    required this.nurseryService,
    required this.batch,
  });

  @override
  State<BatchDetailScreen> createState() =>
      _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen> {
  String message = '';

  // Update the calculated field while typing
  void updateCalculatedValue(
    String inputType,
    TextEditingController germinatedController,
    TextEditingController healthyController,
    TextEditingController damagedController,
    StateSetter setDialogState,
  ) {
    int? germinated =
        int.tryParse(germinatedController.text);

    if (germinated == null) {
      return;
    }

    if (inputType == 'Healthy') {
      int? healthy = int.tryParse(healthyController.text);

      if (healthy != null) {
        int damaged = germinated - healthy;

        setDialogState(() {
          damagedController.text =
              damaged >= 0 ? damaged.toString() : '';
        });
      }
    } else {
      int? damaged = int.tryParse(damagedController.text);

      if (damaged != null) {
        int healthy = germinated - damaged;

        setDialogState(() {
          healthyController.text =
              healthy >= 0 ? healthy.toString() : '';
        });
      }
    }
  }

  // Add a growth record
  Future<void> addGrowthRecord() async {
    TextEditingController germinatedController =
        TextEditingController();

    TextEditingController healthyController =
        TextEditingController();

    TextEditingController damagedController =
        TextEditingController();

    TextEditingController reasonController =
        TextEditingController();

    String lastInput = 'Healthy';
    String error = '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Growth Record'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: germinatedController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Germinated',
                        ),
                        onChanged: (value) {
                          updateCalculatedValue(
                            lastInput,
                            germinatedController,
                            healthyController,
                            damagedController,
                            setDialogState,
                          );
                          setDialogState(() {});
                        },
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: healthyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Healthy',
                        ),
                        onChanged: (value) {
                          lastInput = 'Healthy';

                          updateCalculatedValue(
                            'Healthy',
                            germinatedController,
                            healthyController,
                            damagedController,
                            setDialogState,
                          );
                          setDialogState(() {});
                        },
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: damagedController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Damaged',
                        ),
                        onChanged: (value) {
                          lastInput = 'Damaged';

                          updateCalculatedValue(
                            'Damaged',
                            germinatedController,
                            healthyController,
                            damagedController,
                            setDialogState,
                          );
                          setDialogState(() {});
                        },
                      ),

                      if ((int.tryParse(damagedController.text) ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextField(
                            controller: reasonController,
                            decoration: const InputDecoration(
                              labelText: 'Damage reason (optional)',
                              hintText: 'e.g. pests, too much water',
                            ),
                          ),
                        ),

                      if (error.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            error,
                            style: const TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    int? germinated = int.tryParse(
                      germinatedController.text,
                    );

                    int? healthy = int.tryParse(
                      healthyController.text,
                    );

                    int? damaged = int.tryParse(
                      damagedController.text,
                    );

                    if (germinated == null ||
                        healthy == null ||
                        damaged == null) {
                      setDialogState(() {
                        error = 'Please enter valid numbers.';
                      });
                      return;
                    }

                    if (germinated < 0 ||
                        healthy < 0 ||
                        damaged < 0) {
                      setDialogState(() {
                        error = 'Numbers cannot be negative.';
                      });
                      return;
                    }

                    if (healthy + damaged != germinated) {
                      setDialogState(() {
                        error =
                            'Healthy + Damaged must equal Germinated.';
                      });
                      return;
                    }

                    if (germinated > widget.batch.quantity) {
                      setDialogState(() {
                        error =
                            'Germinated cannot exceed batch quantity.';
                      });
                      return;
                    }

                    try {
                      GrowthRecord record = GrowthRecord(
                        date: DateTime.now(),
                        germinated: germinated,
                        healthy: healthy,
                        damaged: damaged,
                        damageReason:
                            damaged > 0 ? reasonController.text.trim() : '',
                      );

                      widget.nurseryService.addGrowthRecord(
                        widget.batch.id,
                        record,
                      );

                      setState(() {
                        message =
                            'Growth record added successfully.';
                      });

                      Navigator.pop(dialogContext);
                    } catch (e) {
                      setDialogState(() {
                        error = e.toString();
                      });
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    // Wait for the dialog to finish closing
    Future.delayed(const Duration(seconds: 1), () {
      germinatedController.dispose();
      healthyController.dispose();
      damagedController.dispose();
      reasonController.dispose();
    });
  }

  // Approve a batch
  Future<void> approveBatch() async {
    // Too early: show why and do not open the dialog
    if (!widget.batch.isReadyDateReached) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot approve yet. Expected ready date is '
            '${formatDate(widget.batch.readyDate)}.',
          ),
        ),
      );
      return;
    }

    // Start with the latest healthy count, if there is one
    TextEditingController quantityController = TextEditingController(
      text: (widget.batch.growthRecords.isEmpty
              ? widget.batch.quantity
              : widget.batch.growthRecords.last.healthy)
          .toString(),
    );

    String error = '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Approve Batch'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available healthy quantity',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                    ),
                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          error,
                          style: const TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    int? quantity = int.tryParse(
                      quantityController.text,
                    );

                    if (quantity == null ||
                        quantity <= 0 ||
                        quantity > widget.batch.quantity) {
                      setDialogState(() {
                        error = 'Please enter a valid quantity.';
                      });
                      return;
                    }

                    try {
                      widget.nurseryService.approveBatch(
                        widget.batch.id,
                        quantity,
                      );

                      setState(() {
                        message = 'Batch approved successfully.';
                      });

                      Navigator.pop(dialogContext);
                    } catch (e) {
                      setDialogState(() {
                        error = e.toString();
                      });
                    }
                  },
                  child: const Text('Approve'),
                ),
              ],
            );
          },
        );
      },
    );

    // Wait for the dialog to finish closing
    Future.delayed(const Duration(seconds: 1), () {
      quantityController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    ProductionBatch batch = widget.batch;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: borderColor,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    batch.seedlingType.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Batch ID: ${batch.id}'),
                  const SizedBox(height: 10),
                  StatusBadge(batchStatusName(batch)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Batch Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            detailRow(
              'Sowing Date',
              formatDate(batch.sowingDate),
            ),
            detailRow(
              'Growing Days',
              '${batch.seedlingType.growingDays} days',
            ),
            detailRow(
              'Expected Ready Date',
              formatDate(batch.readyDate),
            ),
            detailRow(
              'Total Quantity',
              '${batch.quantity}',
            ),
            detailRow(
              'Available Quantity',
              '${batch.availableQuantity}',
            ),

            if (batch.seedlingType.price != null)
              detailRow('Price', formatPrice(batch.seedlingType)),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Growth Records',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (batch.status == BatchStatus.growing)
                  IconButton(
                    onPressed: addGrowthRecord,
                    icon: const Icon(
                      Icons.add_circle,
                      color: Colors.green,
                      size: 30,
                    ),
                  ),
              ],
            ),

            if (batch.growthRecords.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No growth records yet.'),
              )
            else
              Column(
                children: batch.growthRecords.map((record) {
                  return Card(
                    child: ListTile(
                      title: Text(
                        formatDate(record.date),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Germinated: ${record.germinated}\n'
                        'Healthy: ${record.healthy}\n'
                        'Damaged: ${record.damaged}'
                        '${record.damageReason.isEmpty ? '' : '\nReason: ${record.damageReason}'}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                }).toList(),
              ),

            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  message,
                  style: TextStyle(
                    color: Colors.green,
                  ),
                ),
              ),

            const SizedBox(height: 24),

            if (batch.status == BatchStatus.growing)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BatchFormScreen(
                              nurseryService: widget.nurseryService,
                              batch: batch,
                            ),
                          ),
                        );
                        setState(() {});
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: approveBatch,
                      child: const Text('Approve Ready'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Display batch information
  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
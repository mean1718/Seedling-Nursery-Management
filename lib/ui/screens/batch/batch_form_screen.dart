import 'package:flutter/material.dart';

import '../../../model/production_batch.dart';
import '../../../model/seedling_type.dart';
import '../../../service/nursery_service.dart';
import '../../widgets/formatters.dart';

class BatchFormScreen extends StatefulWidget {
  final NurseryService nurseryService;
  final ProductionBatch? batch;

  const BatchFormScreen({
    super.key,
    required this.nurseryService,
    this.batch,
  });

  @override
  State<BatchFormScreen> createState() => _BatchFormScreenState();
}

class _BatchFormScreenState extends State<BatchFormScreen> {
  final TextEditingController quantityController =
      TextEditingController();

  SeedlingType? selectedSeedling;
  DateTime selectedDate = DateTime.now();

  String message = '';
  bool isError = false;

  bool get isEditing => widget.batch != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      selectedSeedling = widget.batch!.seedlingType;
      selectedDate = widget.batch!.sowingDate;
      quantityController.text =
          widget.batch!.quantity.toString();
    }
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  // Add a new seedling type
  Future<void> addNewSeedling() async {
    TextEditingController nameController =
        TextEditingController();
    TextEditingController daysController =
        TextEditingController();
    TextEditingController priceController =
        TextEditingController();

    String error = '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Seedling'),
              content: SizedBox(
                width: 320,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Seedling Name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: daysController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Growing Days',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: priceController,
                        keyboardType:
                            TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Price (៛)',
                          hintText: 'Enter price',
                        ),
                      ),
                      const SizedBox(height: 12),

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
                    String name = nameController.text.trim();
                    int? days = int.tryParse(daysController.text);

                    double? price;

                    if (priceController.text.trim().isNotEmpty) {
                      price = int.tryParse(
                        priceController.text.trim(),
                      )?.toDouble();
                    }

                    if (name.isEmpty ||
                        days == null ||
                        days <= 0) {
                      setDialogState(() {
                        error =
                            'Enter a name and valid growing days.';
                      });
                      return;
                    }

                    // A price is needed, or it cannot be ordered
                    if (price == null || price <= 0) {
                      setDialogState(() {
                        error = 'Please enter a valid price.';
                      });
                      return;
                    }

                    bool nameExists = false;

                    for (SeedlingType type
                        in widget.nurseryService.seedlingTypes) {
                      if (type.name.toLowerCase() ==
                          name.toLowerCase()) {
                        nameExists = true;
                      }
                    }

                    if (nameExists) {
                      setDialogState(() {
                        error = 'This seedling already exists.';
                      });
                      return;
                    }

                    int number =
                        widget.nurseryService.seedlingTypes.length + 1;

                    SeedlingType newSeedling = SeedlingType(
                      id: 'S${number.toString().padLeft(3, '0')}',
                      name: name,
                      growingDays: days,
                      price: price,
                    );

                    try {
                      widget.nurseryService
                          .addSeedlingType(newSeedling);

                      setState(() {
                        selectedSeedling = newSeedling;
                        message = 'New seedling added successfully.';
                        isError = false;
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
      nameController.dispose();
      daysController.dispose();
      priceController.dispose();
    });
  }

  // Choose sowing date
  Future<void> chooseDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Save batch
  void saveBatch() {
    int? quantity = int.tryParse(quantityController.text);

    if (selectedSeedling == null) {
      setState(() {
        message = 'Please select a seedling type.';
        isError = true;
      });
      return;
    }

    if (quantity == null || quantity <= 0) {
      setState(() {
        message = 'Please enter a quantity greater than zero.';
        isError = true;
      });
      return;
    }

    try {
      if (isEditing) {
        widget.nurseryService.updateBatch(
          widget.batch!.id,
          selectedSeedling!,
          selectedDate,
          quantity,
        );
      } else {
        final number = widget.nurseryService.batches.length + 1;

        ProductionBatch newBatch = ProductionBatch(
          id: 'B${number.toString().padLeft(3, '0')}',
          seedlingType: selectedSeedling!,
          sowingDate: selectedDate,
          quantity: quantity,
        );

        widget.nurseryService.addBatch(newBatch);
      }

      Navigator.pop(context);
    } catch (e) {
      setState(() {
        message = e.toString();
        isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<DropdownMenuItem<SeedlingType>> seedlingItems = [];

    for (SeedlingType type
        in widget.nurseryService.seedlingTypes) {
      seedlingItems.add(
        DropdownMenuItem<SeedlingType>(
          value: type,
          child: Text(
            type.name,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    DateTime readyDate = selectedDate;

    if (selectedSeedling != null) {
      readyDate = selectedDate.add(
        Duration(days: selectedSeedling!.growingDays),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Batch' : 'Add Batch'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seedling Type',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: DropdownButtonFormField<SeedlingType>(
                initialValue: selectedSeedling,
                isExpanded: true,
                decoration: InputDecoration(
                  hintText: 'Select seedling',
                ),
                items: seedlingItems,
                onChanged: (value) {
                  setState(() {
                    selectedSeedling = value;
                  });
                },
              ),
            ),

            TextButton.icon(
              onPressed: addNewSeedling,
              icon: const Icon(Icons.add),
              label: const Text('Add New Seedling'),
            ),

            const SizedBox(height: 16),

            const Text(
              'Sowing Date',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: chooseDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                formatDate(selectedDate),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Growing Days',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            infoBox(
                selectedSeedling == null
                    ? 'Select seedling first'
                    : '${selectedSeedling!.growingDays} days'),

            const SizedBox(height: 16),

            const Text(
              'Expected Ready Date',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            infoBox(
                selectedSeedling == null
                    ? 'Select seedling first'
                    : formatDate(readyDate), borderColor: Colors.green),

            const SizedBox(height: 16),

            const Text(
              'Quantity',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter quantity',
              ),
            ),

            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  message,
                  style: TextStyle(
                    color: isError ? Colors.red : Colors.green,
                  ),
                ),
              ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveBatch,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget infoBox(String text, {Color borderColor = const Color(0xFFA5D6A7)}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text),
    );
  }
}
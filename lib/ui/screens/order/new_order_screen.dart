import 'package:flutter/material.dart';

import '../../../model/customer.dart';
import '../../../service/nursery_service.dart';
import 'add_item_screen.dart';

class NewOrderScreen extends StatefulWidget {
  final NurseryService nurseryService;

  const NewOrderScreen({super.key, required this.nurseryService});

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  String searchText = '';
  Customer? selectedCustomer;

  Future<void> addCustomer() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (context) => AddCustomerDialog(
        nurseryService: widget.nurseryService,
      ),
    );

    if (customer != null) {
      setState(() => selectedCustomer = customer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = searchText.toLowerCase();
    final customers = widget.nurseryService.customers
        .where((c) =>
            c.name.toLowerCase().contains(query) || c.phone.contains(query))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('New Order')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search customer...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => searchText = value),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: customers.isEmpty
                  ? const Center(child: Text('No customers found'))
                  : ListView.builder(
                      itemCount: customers.length,
                      itemBuilder: (context, index) =>
                          customerCard(customers[index]),
                    ),
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: addCustomer,
                icon: const Icon(Icons.add),
                label: const Text('Add New Customer'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                // Disabled until a customer is selected
                onPressed: selectedCustomer == null
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddItemScreen(
                              nurseryService: widget.nurseryService,
                              customer: selectedCustomer!,
                            ),
                          ),
                        ),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget customerCard(Customer customer) {
    final isSelected = selectedCustomer == customer;

    return Card(
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: Colors.green,
        ),
        title: Text(customer.name),
        subtitle: Text(
          customer.address.isEmpty
              ? customer.phone
              : '${customer.phone}, ${customer.address}',
        ),
        onTap: () => setState(() => selectedCustomer = customer),
      ),
    );
  }
}

class AddCustomerDialog extends StatefulWidget {
  final NurseryService nurseryService;

  const AddCustomerDialog({super.key, required this.nurseryService});

  @override
  State<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends State<AddCustomerDialog> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  String error = '';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void save() {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      setState(() => error = 'Please enter a name and phone number.');
      return;
    }

    final number = widget.nurseryService.customers.length + 1;
    final customer = Customer(
      id: 'C${number.toString().padLeft(3, '0')}',
      name: name,
      phone: phone,
      address: addressController.text.trim(),
    );

    try {
      widget.nurseryService.addCustomer(customer);
      Navigator.pop(context, customer);
    } on ArgumentError catch (e) {
      setState(() => error = '${e.message}');
    }
  }

  Widget inputField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Customer'),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              inputField(nameController, 'Name'),
              inputField(
                phoneController,
                'Phone',
                keyboardType: TextInputType.phone,
              ),
              inputField(addressController, 'Address (optional)'),
              if (error.isNotEmpty)
                Text(error, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: save, child: const Text('Save')),
      ],
    );
  }
}
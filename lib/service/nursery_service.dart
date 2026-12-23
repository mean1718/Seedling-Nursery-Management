import '../model/customer.dart';
import '../model/customer_order.dart';
import '../model/growth_record.dart';
import '../model/order_detail.dart';
import '../model/payment.dart';
import '../model/production_batch.dart';
import '../model/seedling_type.dart';

// manage the main nursery operations
class NurseryService {
  final List<SeedlingType> seedlingTypes = [];
  final List<ProductionBatch> batches = [];
  final List<Customer> customers = [];
  final List<CustomerOrder> orders = [];

  // seedling type operation

  // add a new seedling type
  void addSeedlingType(SeedlingType type) {
    if (findSeedlingTypeById(type.id) != null) {
      throw ArgumentError('Seedling type ID already exists.');
    }
    // "Tomato", "tomato" and " Tomato " are the same name
    final name = type.name.trim().toLowerCase();
    if (seedlingTypes.any((t) => t.name.trim().toLowerCase() == name)) {
      throw ArgumentError('This seedling name already exists.');
    }
    seedlingTypes.add(type);
  }

  // find a seedling type by id
  SeedlingType? findSeedlingTypeById(String id) {
    for (SeedlingType type in seedlingTypes) {
      if (type.id == id) {
        return type;
      }
    }
    return null;
  }

  // production batch operation

  // add a new production batch
  void addBatch(ProductionBatch batch) {
    if (findBatchById(batch.id) != null) {
      throw ArgumentError('Batch ID already exists.');
    }
    if (!seedlingTypes.contains(batch.seedlingType)) {
      throw ArgumentError('Seedling type is not registered.');
    }
    if (batch.quantity <= 0) {
      throw ArgumentError('Batch quantity must be greater than zero.');
    }
    batches.add(batch);
  }

  // find a production batch by id
  ProductionBatch? findBatchById(String id) {
    for (ProductionBatch batch in batches) {
      if (batch.id == id) {
        return batch;
      }
    }
    return null;
  }

  // update an existing production batch
  void updateBatch(
    String id,
    SeedlingType seedlingType,
    DateTime sowingDate,
    int quantity,
  ) {
    ProductionBatch? batch = findBatchById(id);

    if (batch == null) {
      throw ArgumentError('Batch does not exist.');
    }

    if (batch.status != BatchStatus.growing) {
      throw StateError('Only growing batches can be edited.');
    }

    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero.');
    }

    if (!seedlingTypes.contains(seedlingType)) {
      throw ArgumentError('Seedling type is not registered.');
    }

    if (batch.growthRecords.isNotEmpty &&
        (quantity < batch.growthRecords.last.germinated ||
            sowingDate.isAfter(batch.growthRecords.first.date))) {
      throw ArgumentError('This change conflicts with the growth records.');
    }

    batch.seedlingType = seedlingType;
    batch.sowingDate = sowingDate;
    batch.quantity = quantity;
  }

  // get all production batches
  List<ProductionBatch> getAllBatches() {
    return batches;
  }

  // search production batches by seedling name or batch id
  List<ProductionBatch> searchBatches(String keyword) {
    List<ProductionBatch> result = [];

    for (ProductionBatch batch in batches) {
      if (batch.id.toLowerCase().contains(keyword.toLowerCase()) ||
          batch.seedlingType.name
              .toLowerCase()
              .contains(keyword.toLowerCase())) {
        result.add(batch);
      }
    }

    return result;
  }

  // filter production batches by status
  List<ProductionBatch> filterBatchesByStatus(BatchStatus status) {
    List<ProductionBatch> result = [];

    for (ProductionBatch batch in batches) {
      if (batch.status == status) {
        result.add(batch);
      }
    }

    return result;
  }

  // add a growth record to a batch
  void addGrowthRecord(String batchId, GrowthRecord record) {
    ProductionBatch? batch = findBatchById(batchId);

    if (batch == null) {
      throw ArgumentError('Batch does not exist.');
    }

    if (batch.status != BatchStatus.growing) {
      throw StateError('Only growing batches can receive growth records.');
    }

    if (record.germinated > batch.quantity) {
      throw ArgumentError(
        'Germinated quantity cannot exceed batch quantity.',
      );
    }

    if (record.date.isBefore(batch.sowingDate)) {
      throw ArgumentError(
        'Growth record cannot be before the sowing date.',
      );
    }

    if (batch.growthRecords.isNotEmpty &&
        record.date.isBefore(batch.growthRecords.last.date)) {
      throw ArgumentError(
        'Growth records must be added in date order.',
      );
    }

    batch.addGrowthRecord(record);
  }

  // approve a batch and update its available quantity
  void approveBatch(String batchId, int approvedQuantity) {
    ProductionBatch? batch = findBatchById(batchId);

    if (batch == null) {
      throw ArgumentError('Batch does not exist.');
    }

    if (batch.status != BatchStatus.growing) {
      throw StateError('Only growing batches can be approved.');
    }

    if (!batch.isReadyDateReached) {
      throw StateError('This batch has not reached its expected ready date.');
    }

    if (approvedQuantity <= 0 ||
        approvedQuantity > batch.quantity) {
      throw ArgumentError(
        'Approved quantity must be between 1 and batch quantity.',
      );
    }

    batch.approveAsReady(
      approvedQuantity: approvedQuantity,
    );
  }

  // customer operation

  // add a new customer
  void addCustomer(Customer customer) {
    if (findCustomerById(customer.id) != null) {
      throw ArgumentError('Customer ID already exists.');
    }
    final name = customer.name.trim().toLowerCase();
    if (customers.any((c) => c.name.trim().toLowerCase() == name)) {
      throw ArgumentError('This customer name already exists.');
    }
    // Ignore spaces and dashes: "012 345-678" is "012345678"
    String digits(String phone) => phone.replaceAll(RegExp(r'[\s-]'), '');
    if (customers.any((c) => digits(c.phone) == digits(customer.phone))) {
      throw ArgumentError('This phone number already exists.');
    }
    customers.add(customer);
  }

  // find a customer by id
  Customer? findCustomerById(String id) {
    for (Customer customer in customers) {
      if (customer.id == id) {
        return customer;
      }
    }
    return null;
  }

  // customer order operation

  // add a new order and reduce the batch stock
  void addOrder(CustomerOrder order) {
    if (findOrderById(order.id) != null) {
      throw ArgumentError('Order ID already exists.');
    }

    if (!customers.contains(order.customer)) {
      throw ArgumentError('Customer is not registered.');
    }

    if (order.details.isEmpty) {
      throw ArgumentError('Order must contain at least one item.');
    }

    // calculate the total quantity needed from each batch
    Map<ProductionBatch, int> quantities = {};

    for (OrderDetail detail in order.details) {
      ProductionBatch batch = detail.batch;

      if (!batches.contains(batch)) {
        throw ArgumentError('Batch is not registered.');
      }

      if (batch.status != BatchStatus.ready) {
        throw StateError('Only ready batches can be ordered.');
      }

      if (detail.quantity <= 0) {
        throw ArgumentError(
          'Order quantity must be greater than zero.',
        );
      }

      if (quantities.containsKey(batch)) {
        quantities[batch] = quantities[batch]! + detail.quantity;
      } else {
        quantities[batch] = detail.quantity;
      }
    }

    // check stock before reducing any quantity
    for (ProductionBatch batch in quantities.keys) {
      int neededQuantity = quantities[batch]!;

      if (neededQuantity > batch.availableQuantity) {
        throw StateError(
          'Not enough seedlings in batch ${batch.id}.',
        );
      }
    }

    // reduce stock after all checks pass
    for (ProductionBatch batch in quantities.keys) {
      int neededQuantity = quantities[batch]!;
      batch.reduceStock(neededQuantity);
    }

    // save the order
    orders.add(order);
  }

  // find an order by id
  CustomerOrder? findOrderById(String id) {
    for (CustomerOrder order in orders) {
      if (order.id == id) {
        return order;
      }
    }

    return null;
  }

  // payment operation

  // add a payment to an order
  void addPayment(String orderId, Payment payment) {
    CustomerOrder? order = findOrderById(orderId);

    if (order == null) {
      throw ArgumentError('Order does not exist.');
    }

    if (payment.amount <= 0) {
      throw ArgumentError('Payment amount must be greater than zero.');
    }

    // check whether the payment id already exists
    for (CustomerOrder existingOrder in orders) {
      for (Payment existingPayment in existingOrder.payments) {
        if (existingPayment.id == payment.id) {
          throw ArgumentError('Payment ID already exists.');
        }
      }
    }

    // prevent payment from exceeding the remaining balance
    if (payment.amount > order.balance) {
      throw ArgumentError(
        'Payment cannot exceed the remaining balance.',
      );
    }

    order.payments.add(payment);
  }
}
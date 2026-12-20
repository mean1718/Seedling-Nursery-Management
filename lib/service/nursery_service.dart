
import '../model/customer.dart';
import '../model/customer_order.dart';
import '../model/growth_record.dart';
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
    seedlingTypes.add(type);
  }

  // find a seedling type by id
  SeedlingType? findSeedlingTypeById(String id) {
    for (final type in seedlingTypes) {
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
    for (final batch in batches) {
      if (batch.id == id) {
        return batch;
      }
    }
    return null;
  }

  // add a growth record to a batch
  void addGrowthRecord(String batchId, GrowthRecord record) {
    final batch = findBatchById(batchId);

    if (batch == null) {
      throw ArgumentError('Batch does not exist.');
    }

    if (batch.status == BatchStatus.cancelled ||
        batch.status == BatchStatus.completed) {
      throw StateError('This batch cannot receive growth records.');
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
    final batch = findBatchById(batchId);

    if (batch == null) {
      throw ArgumentError('Batch does not exist.');
    }

    if (batch.status != BatchStatus.growing) {
      throw StateError('Only growing batches can be approved.');
    }

    if (approvedQuantity <= 0 ||
        approvedQuantity > batch.quantity) {
      throw ArgumentError(
        'Approved quantity must be between 1 and batch quantity.',
      );
    }

    batch.approveAsReady(approvedQuantity: approvedQuantity);
  }

  // customer operation

  // add a new customer
  void addCustomer(Customer customer) {
    if (findCustomerById(customer.id) != null) {
      throw ArgumentError('Customer ID already exists.');
    }
    customers.add(customer);
  }

  // find a customer by id
  Customer? findCustomerById(String id) {
    for (final customer in customers) {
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
    final Map<ProductionBatch, int> quantities = {};

    for (final detail in order.details) {
      final batch = detail.batch;

      if (!batches.contains(batch)) {
        throw ArgumentError('Batch is not registered.');
      }

      if (batch.status != BatchStatus.ready) {
        throw StateError('Only ready batches can be ordered.');
      }

      quantities[batch] =
          (quantities[batch] ?? 0) + detail.quantity;
    }

    // check stock before reducing any quantity
    for (final entry in quantities.entries) {
      if (entry.value > entry.key.availableQuantity) {
        throw StateError(
          'Not enough seedlings in batch ${entry.key.id}.',
        );
      }
    }

    // reduce the stock after all checks pass
    for (final entry in quantities.entries) {
      entry.key.reduceStock(entry.value);
    }

    orders.add(order);
  }

  // find an order by id
  CustomerOrder? findOrderById(String id) {
    for (final order in orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  // payment operation

  // add a payment to an order
  void addPayment(String orderId, Payment payment) {
    final order = findOrderById(orderId);

    if (order == null) {
      throw ArgumentError('Order does not exist.');
    }

    // check whether the payment id already exists
    for (final existingOrder in orders) {
      for (final existingPayment in existingOrder.payments) {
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

import 'package:flutter_test/flutter_test.dart';

import 'package:seedling_nursery_management/model/customer.dart';
import 'package:seedling_nursery_management/model/customer_order.dart';
import 'package:seedling_nursery_management/model/growth_record.dart';
import 'package:seedling_nursery_management/model/order_detail.dart';
import 'package:seedling_nursery_management/model/payment.dart';
import 'package:seedling_nursery_management/model/production_batch.dart';
import 'package:seedling_nursery_management/model/seedling_type.dart';
import 'package:seedling_nursery_management/service/nursery_service.dart';

void main() {
  late NurseryService service;
  late SeedlingType tomato;
  late Customer dara;

  // A fresh service and data before every test
  setUp(() {
    service = NurseryService();
    tomato = SeedlingType(
        id: 'S001', name: 'Tomato', growingDays: 30, price: 1000);
    dara = Customer(
        id: 'C001', name: 'Dara', phone: '012345678', address: 'Phnom Penh');
  });

  ProductionBatch newBatch({
    int quantity = 100,
    BatchStatus status = BatchStatus.growing,
  }) {
    return ProductionBatch(
      id: 'B001',
      seedlingType: tomato,
      sowingDate: DateTime(2026, 1, 1),
      quantity: quantity,
      status: status,
    );
  }

  ProductionBatch addBatch({BatchStatus status = BatchStatus.growing}) {
    service.addSeedlingType(tomato);
    final batch = newBatch(status: status);
    service.addBatch(batch);
    return batch;
  }

  ProductionBatch addReadyBatch([int stock = 100]) {
    final batch = addBatch();
    batch.approveAsReady(approvedQuantity: stock);
    return batch;
  }

  CustomerOrder newOrder(ProductionBatch batch, List<int> quantities) {
    return CustomerOrder(
      id: 'O001',
      customer: dara,
      date: DateTime(2026, 2, 1),
      details: [
        for (final quantity in quantities)
          OrderDetail(batch: batch, quantity: quantity, unitPrice: 1000),
      ],
    );
  }

  // An order of 10 seedlings, total 10000
  CustomerOrder addOrder() {
    final batch = addReadyBatch();
    service.addCustomer(dara);
    final order = newOrder(batch, [10]);
    service.addOrder(order);
    return order;
  }

  Payment newPayment(String id, double amount) {
    return Payment(
      id: id,
      amount: amount,
      date: DateTime(2026, 2, 2),
      method: PaymentMethod.cash,
    );
  }

  GrowthRecord newRecord({DateTime? date, int germinated = 80}) {
    return GrowthRecord(
      date: date ?? DateTime(2026, 1, 10),
      germinated: germinated,
      healthy: 70,
      damaged: 5,
    );
  }

  group('Seedling Type Tests', () {
    test('Add and find a seedling type', () {
      service.addSeedlingType(tomato);

      expect(service.findSeedlingTypeById('S001'), tomato);
    });

    test('Reject duplicate seedling type ID', () {
      service.addSeedlingType(tomato);
      final mango =
          SeedlingType(id: 'S001', name: 'Mango', growingDays: 60, price: 2000);

      expect(() => service.addSeedlingType(mango), throwsArgumentError);
    });
  });

  group('Production Batch Tests', () {
    test('Add and find a production batch', () {
      final batch = addBatch();

      expect(service.findBatchById('B001'), batch);
    });

    test('Reject batch with an unregistered seedling type', () {
      expect(() => service.addBatch(newBatch()), throwsArgumentError);
    });

    test('Reject batch with zero quantity', () {
      expect(() => newBatch(quantity: 0), throwsArgumentError);
    });

    test('Calculate the expected ready date from the growing days', () {
      final batch = newBatch();

      expect(batch.readyDate.difference(batch.sowingDate).inDays, 30);
    });

    test('Reject duplicate batch ID', () {
      addBatch();

      expect(() => service.addBatch(newBatch()), throwsArgumentError);
    });

    test('Approve a growing batch as ready', () {
      final batch = addBatch();

      service.approveBatch('B001', 90);

      expect(batch.status, BatchStatus.ready);
      expect(batch.availableQuantity, 90);
    });

    test('Reject approving a batch that is not growing', () {
      addBatch(status: BatchStatus.ready);

      expect(() => service.approveBatch('B001', 50), throwsStateError);
    });

    test('Reject approved quantity greater than the batch quantity', () {
      addBatch();

      expect(() => service.approveBatch('B001', 101), throwsArgumentError);
    });
  });

  group('Growth Record Tests', () {
    test('Add a growth record to an existing batch', () {
      final batch = addBatch();
      final record = newRecord();

      service.addGrowthRecord('B001', record);

      expect(batch.growthRecords, [record]);
    });

    test('Reject growth record exceeding batch quantity', () {
      addBatch();

      expect(
        () => service.addGrowthRecord('B001', newRecord(germinated: 120)),
        throwsArgumentError,
      );
    });

    test('Reject growth record for a ready batch', () {
      addBatch(status: BatchStatus.ready);

      expect(
        () => service.addGrowthRecord('B001', newRecord()),
        throwsStateError,
      );
    });

    test('Reject growth record before the sowing date', () {
      addBatch();
      final record = newRecord(date: DateTime(2025, 12, 31));

      expect(
        () => service.addGrowthRecord('B001', record),
        throwsArgumentError,
      );
    });
  });

  group('Customer Tests', () {
    test('Add and find a customer', () {
      service.addCustomer(dara);

      expect(service.findCustomerById('C001'), dara);
    });

    test('Reject duplicate customer ID', () {
      service.addCustomer(dara);
      final sokha = Customer(
          id: 'C001', name: 'Sokha', phone: '098765432', address: 'Kandal');

      expect(() => service.addCustomer(sokha), throwsArgumentError);
    });
  });

  group('Customer Order Tests', () {
    test('Create an order and reserve available seedlings', () {
      final batch = addReadyBatch();
      service.addCustomer(dara);
      final order = newOrder(batch, [20]);

      service.addOrder(order);

      expect(service.findOrderById('O001'), order);
      expect(batch.availableQuantity, 80);
    });

    test('Reject order when requested quantity exceeds available stock', () {
      final batch = addReadyBatch(10);
      service.addCustomer(dara);

      expect(
        () => service.addOrder(newOrder(batch, [20])),
        throwsStateError,
      );
      expect(batch.availableQuantity, 10);
      expect(service.orders, isEmpty);
    });

    test('Reject an order from a batch that is not ready', () {
      final batch = addBatch();
      service.addCustomer(dara);

      expect(
        () => service.addOrder(newOrder(batch, [10])),
        throwsStateError,
      );
    });

    test('Reject an order with no items', () {
      service.addCustomer(dara);

      expect(
        () => service.addOrder(newOrder(newBatch(), [])),
        throwsArgumentError,
      );
      expect(service.orders, isEmpty);
    });

    test('Keep a batch ready with zero stock when all is sold', () {
      final batch = addReadyBatch();
      service.addCustomer(dara);

      service.addOrder(newOrder(batch, [100]));

      expect(batch.availableQuantity, 0);
      expect(batch.status, BatchStatus.ready);
    });

    test('Reject an order when the same batch is added twice and exceeds stock',
        () {
      final batch = addReadyBatch(30);
      service.addCustomer(dara);

      expect(
        () => service.addOrder(newOrder(batch, [20, 20])),
        throwsStateError,
      );
      expect(batch.availableQuantity, 30);
      expect(service.orders, isEmpty);
    });

    test('Reject an order from an unregistered customer', () {
      final batch = addReadyBatch();

      expect(
        () => service.addOrder(newOrder(batch, [10])),
        throwsArgumentError,
      );
    });

    test('Reject an order item with zero quantity', () {
      expect(() => newOrder(newBatch(), [0]), throwsArgumentError);
    });
  });

  group('Payment Tests', () {
    test('Add a payment to an existing order', () {
      final order = addOrder();

      service.addPayment('O001', newPayment('P001', 5000));

      expect(order.payments.length, 1);
      expect(order.paid, 5000);
      expect(order.paymentStatus, PaymentStatus.partiallyPaid);
    });

    test('Reject payment for a non-existing order', () {
      expect(
        () => service.addPayment('O999', newPayment('P001', 5000)),
        throwsArgumentError,
      );
    });

    test('Reject a payment greater than the remaining balance', () {
      final order = addOrder();

      expect(
        () => service.addPayment('O001', newPayment('P001', 10001)),
        throwsArgumentError,
      );
      expect(order.payments, isEmpty);
      expect(order.paymentStatus, PaymentStatus.partiallyPaid);
    });

    test('Mark the order as paid when payments equal the total', () {
      final order = addOrder();

      service.addPayment('O001', newPayment('P001', 4000));
      service.addPayment('O001', newPayment('P002', 6000));

      expect(order.payments.length, 2);
      expect(order.paid, 10000);
      expect(order.balance, 0);
      expect(order.paymentStatus, PaymentStatus.paid);
    });

    test('Reject duplicate payment ID', () {
      final order = addOrder();
      service.addPayment('O001', newPayment('P001', 5000));

      expect(
        () => service.addPayment('O001', newPayment('P001', 1000)),
        throwsArgumentError,
      );
      expect(order.payments.length, 1);
    });

    test('Reject a payment amount of zero or less', () {
      expect(() => newPayment('P001', 0), throwsArgumentError);
      expect(() => newPayment('P002', -500), throwsArgumentError);
    });
  });
}
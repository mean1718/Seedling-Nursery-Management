import 'customer.dart';
import 'order_detail.dart';
import 'payment.dart';

enum PaymentStatus {
  unpaid,
  partiallyPaid,
  paid,
}

class CustomerOrder {
  final String id;
  final Customer customer;
  final DateTime date;
  final List<OrderDetail> details;
  final List<Payment> payments = [];

  CustomerOrder({
    required this.id,
    required this.customer,
    required this.date,
    List<OrderDetail>? details,
  }) : details = List<OrderDetail>.from(details ?? []);

  double get total {
    double sum = 0;

    for (final detail in details) {
      sum += detail.subtotal;
    }

    return sum;
  }

  double get paid {
    double sum = 0;

    for (final payment in payments) {
      sum += payment.amount;
    }

    return sum;
  }

  double get balance => total - paid;

  PaymentStatus get paymentStatus {
    if (paid == 0) {
      return PaymentStatus.unpaid;
    }

    if (paid < total) {
      return PaymentStatus.partiallyPaid;
    }

    return PaymentStatus.paid;
  }
}
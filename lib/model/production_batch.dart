import 'growth_record.dart';
import 'seedling_type.dart';

enum BatchStatus { growing, ready }

class ProductionBatch {
  final String id;
  SeedlingType seedlingType;
  DateTime sowingDate;
  int quantity;
  int availableQuantity = 0;
  BatchStatus status;
  final List<GrowthRecord> growthRecords = [];

  ProductionBatch({
    required this.id,
    required this.seedlingType,
    required this.sowingDate,
    required this.quantity,
    this.status = BatchStatus.growing,
  })
   {
    if (quantity <= 0) {
      throw ArgumentError("Quantity must be greater than 0");
    }
  }

  DateTime get readyDate =>
      sowingDate.add(Duration(days: seedlingType.growingDays));

  // True only on or after the expected ready date (the time is ignored)
  bool get isReadyDateReached {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expected = DateTime(readyDate.year, readyDate.month, readyDate.day);
    return !today.isBefore(expected);
  }

  void addGrowthRecord(GrowthRecord record) {
    growthRecords.add(record);
  }
  
  void approveAsReady({required int approvedQuantity}) {
    if (status != BatchStatus.growing) {
      throw StateError('Only growing batches can be approved.');
    }

    if (approvedQuantity <= 0 || approvedQuantity > quantity) {
      throw ArgumentError('Invalid approved quantity.');
    }

    availableQuantity = approvedQuantity;
    status = BatchStatus.ready;
  }

  void reduceStock(int quantity) {
    if (status != BatchStatus.ready) {
      throw StateError('Only ready batches can reduce stock.');
    }

    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero.');
    }

    if (quantity > availableQuantity) {
      throw StateError('Not enough available stock.');
    }

    availableQuantity -= quantity;

  }
}
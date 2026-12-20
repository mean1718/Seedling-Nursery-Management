import 'growth_record.dart';
import 'seedling_type.dart';

enum BatchStatus { growing, ready, completed, cancelled }

class ProductionBatch {
  final String id;
  final SeedlingType seedlingType;
  final DateTime sowingDate;
  final int quantity;
  int availableQuantity = 0;
  BatchStatus status;
   final List<GrowthRecord> growthRecords = [];

  ProductionBatch({
    required this.id,
    required this.seedlingType,
    required this.sowingDate,
    required this.quantity,

    this.status = BatchStatus.growing,

  }) ;

  DateTime get readyDate =>
      sowingDate.add(Duration(days: seedlingType.growingDays));

  void addGrowthRecord(GrowthRecord record) {
    growthRecords.add(record);
  }
  void approveAsReady({required int approvedQuantity}) {
    availableQuantity = approvedQuantity;
    status = BatchStatus.ready;
  }

  void reduceStock(int quantity) {
    availableQuantity -= quantity;

    if (availableQuantity == 0) {
      status = BatchStatus.completed;
    }
  }
}
class SeedlingType {
  final String id;
  String name;
  int growingDays;
  double? price;

  SeedlingType({
    required this.id,
    required this.name,
    required this.growingDays,
    this.price,
  }) {
    if (growingDays <= 0) {
      throw ArgumentError.value(
        growingDays,
        'growingDays',
        'Growing days must be greater than zero.',
      );
    }

    if (price != null && price! < 0) {
      throw ArgumentError.value(
        price,
        'price',
        'Cannot be negative.',
      );
    }
  }
}
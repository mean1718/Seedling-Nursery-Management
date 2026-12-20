class SeedlingType {
  final String id;
  String name;
  int growingDays;
  double price;
  

  SeedlingType({
    required this.id,
    required this.name,
    required this.growingDays,
    required this.price,
    
  }) {
    if (growingDays < 0) {
      throw ArgumentError.value(growingDays, 'growingDays', 'Cannot be negative.');
    }
    if (price < 0) {
      throw ArgumentError.value(price, 'price', 'Cannot be negative.');
    }
  }
  }

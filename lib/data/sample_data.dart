import '../model/seedling_type.dart';
import '../service/nursery_service.dart';

// Create the service and add sample seedling types
NurseryService createNurseryService() {
  NurseryService service = NurseryService();

  // Name, growing days, price (riel). Each name is used only once.
  const seedlings = [
    ('Tomato', 30, 500),
    ('Chili', 45, 500),
    ('Cucumber', 25, 500),
    ('Eggplant', 35, 5000),
    ('Cabbage', 30, 500),
    ('Lettuce', 20, 500),
    ('Papaya', 45, 1000),
    ('Mango', 90, 5000),
    
  ];

  for (int i = 0; i < seedlings.length; i++) {
    final (name, days, price) = seedlings[i];

    service.addSeedlingType(
      SeedlingType(
        id: 'S${(i + 1).toString().padLeft(3, '0')}',
        name: name,
        growingDays: days,
        price: price.toDouble(),
      ),
    );
  }

  return service;
}
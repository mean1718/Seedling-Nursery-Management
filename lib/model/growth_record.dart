class GrowthRecord {
  final DateTime date;
  final int germinated;
  final int healthy;
  final int damaged;

  GrowthRecord({
    required this.date,
    required this.germinated,
    required this.healthy,
    required this.damaged,
  }) {
    if (germinated < 0 || healthy < 0 || damaged < 0) {
      throw ArgumentError('Growth counts cannot be negative.');
    }

    if (healthy + damaged > germinated) {
      throw ArgumentError(
        'Healthy and damaged cannot be more than germinated.',
      );
    }
  }
}
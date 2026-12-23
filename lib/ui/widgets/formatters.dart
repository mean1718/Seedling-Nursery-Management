import '../../model/seedling_type.dart';

String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

String formatRiel(double amount) => '${amount.toStringAsFixed(0)}៛';

String formatPrice(SeedlingType type) =>
    type.price == null ? '' : formatRiel(type.price!);
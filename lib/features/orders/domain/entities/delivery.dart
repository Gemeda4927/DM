/// Delivery pricing and cities served (all amounts in ETB).
abstract final class Delivery {
  static const String defaultCity = 'Addis Ababa';

  static const List<String> cities = [
    'Addis Ababa',
    'Adama',
    'Bahir Dar',
    'Dire Dawa',
    'Gondar',
    'Hawassa',
    'Jimma',
    'Mekelle',
    'Dessie',
    'Harar',
  ];

  static const double addisFee = 150;
  static const double regionalFee = 350;
  static const double freeDeliveryThreshold = 10000;

  static double feeFor(String city, double subtotal) {
    if (subtotal <= 0) return 0;
    if (subtotal >= freeDeliveryThreshold) return 0;
    return city == defaultCity ? addisFee : regionalFee;
  }

  static String etaFor(String city) =>
      city == defaultCity ? 'Same day or next day' : '2–4 business days';
}

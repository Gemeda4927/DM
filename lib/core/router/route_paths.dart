abstract final class RoutePaths {
  static const String shop = '/';
  static const String saved = '/saved';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String checkout = '/checkout';
  static const String notifications = '/notifications';

  static String product(int id) => '/product/$id';
  static String orderSuccess(String id) => '/order-success/$id';
}

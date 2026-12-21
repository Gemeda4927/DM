/// Central place for base URL and endpoint paths.
abstract final class ApiEndpoints {
  /// The DM Beauty API. Defaults to the backend running on this computer,
  /// as the Android emulator sees it (`10.0.2.2` is the host's localhost).
  /// Override with `--dart-define=API_BASE_URL=https://...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4001',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String products = '/products';
  static String product(int id) => '/products/$id';
  static const String orders = '/orders';
}

/// Central place for base URL and endpoint paths.
///
/// The catalog and orders currently use local data sources. When your
/// backend is ready, point [baseUrl] at it and add remote data sources.
abstract final class ApiEndpoints {
  static const String baseUrl = 'https://api.example.com';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String products = '/products';
  static String product(int id) => '/products/$id';
  static const String orders = '/orders';
}

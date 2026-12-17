/// Central place for base URL and endpoint paths.
abstract final class ApiEndpoints {
  // TODO: replace with your real API.
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String posts = '/posts';
  static String post(int id) => '/posts/$id';
}

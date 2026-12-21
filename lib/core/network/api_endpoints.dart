import 'package:flutter/foundation.dart';

/// Central place for base URL and endpoint paths.
abstract final class ApiEndpoints {
  /// The live DM Beauty API on Render.
  static const String _production = 'https://dm-backend-69q7.onrender.com';

  /// The backend running on this computer, as the Android emulator sees it
  /// (`10.0.2.2` is the host's localhost).
  static const String _local = 'http://10.0.2.2:4001';

  /// Release builds use the live API and debug builds the local one.
  /// Override either with `--dart-define=API_BASE_URL=https://...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kReleaseMode ? _production : _local,
  );

  // The free Render plan sleeps when idle and can take up to a minute to wake.
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);

  static const String products = '/products';
  static String product(int id) => '/products/$id';
  static const String orders = '/orders';
}

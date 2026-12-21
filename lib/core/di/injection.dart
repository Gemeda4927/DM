import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_mock_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/cart/presentation/controllers/cart_controller.dart';
import '../../features/favorites/data/datasources/favorites_local_data_source.dart';
import '../../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorites_repository.dart';
import '../../features/favorites/presentation/controllers/favorites_controller.dart';
import '../../features/notifications/data/datasources/notification_local_data_source.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/controllers/notifications_controller.dart';
import '../../features/orders/data/datasources/order_local_data_source.dart';
import '../../features/orders/data/datasources/order_remote_data_source.dart';
import '../../features/orders/data/repositories/order_repository_impl.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/domain/usecases/get_orders.dart';
import '../../features/orders/domain/usecases/place_order.dart';
import '../../features/orders/presentation/controllers/checkout_controller.dart';
import '../../features/orders/presentation/controllers/orders_controller.dart';
import '../../features/products/data/datasources/product_remote_data_source.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/get_product.dart';
import '../../features/products/domain/usecases/get_products.dart';
import '../../features/products/presentation/controllers/product_detail_controller.dart';
import '../../features/products/presentation/controllers/products_controller.dart';
import '../network/dio_client.dart';
import '../router/app_router.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl
    ..registerLazySingleton<Dio>(buildDio)
    ..registerLazySingleton<GoRouter>(buildRouter);

  _initAuth();
  _initProducts();
  _initCart();
  _initOrders();
  _initFavorites();
  _initNotifications();

  // Restore the session and saved items, and load notifications, before the
  // first frame.
  await Future.wait([
    sl<AuthController>().restore(),
    sl<FavoritesController>().load(),
    sl<NotificationsController>().load(),
  ]);
}

void _initAuth() {
  sl
    // Replace AuthMockDataSource with your API before releasing the app.
    ..registerLazySingleton<AuthRemoteDataSource>(AuthMockDataSource.new)
    ..registerLazySingleton<AuthLocalDataSource>(AuthLocalDataSourceImpl.new)
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => AuthController(sl()));
}

void _initFavorites() {
  sl
    ..registerLazySingleton<FavoritesLocalDataSource>(
      FavoritesLocalDataSourceImpl.new,
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => FavoritesController(sl()));
}

void _initNotifications() {
  sl
    ..registerLazySingleton<NotificationLocalDataSource>(
      NotificationLocalDataSourceImpl.new,
    )
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => NotificationsController(sl()));
}

void _initProducts() {
  sl
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetProducts(sl()))
    ..registerLazySingleton(() => GetProduct(sl()))
    ..registerFactory(() => ProductsController(sl()))
    ..registerFactory(() => ProductDetailController(sl()));
}

void _initCart() {
  sl.registerLazySingleton(CartController.new);
}

void _initOrders() {
  sl
    ..registerLazySingleton<OrderRemoteDataSource>(
      () => OrderRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<OrderLocalDataSource>(OrderLocalDataSourceImpl.new)
    ..registerLazySingleton<OrderRepository>(
      () => OrderRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => PlaceOrder(sl()))
    ..registerLazySingleton(() => GetOrders(sl()))
    ..registerLazySingleton(() => OrdersController(sl()))
    ..registerFactory(() => CheckoutController(sl()));
}

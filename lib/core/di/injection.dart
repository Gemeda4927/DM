import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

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
import '../../features/orders/data/repositories/order_repository_impl.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/domain/usecases/get_orders.dart';
import '../../features/orders/domain/usecases/place_order.dart';
import '../../features/orders/presentation/controllers/checkout_controller.dart';
import '../../features/orders/presentation/controllers/orders_controller.dart';
import '../../features/products/data/datasources/product_local_data_source.dart';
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

  _initProducts();
  _initCart();
  _initOrders();
  _initFavorites();
  _initNotifications();

  // Restore saved items and load notifications before the first frame.
  await Future.wait([
    sl<FavoritesController>().load(),
    sl<NotificationsController>().load(),
  ]);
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
    ..registerLazySingleton<ProductLocalDataSource>(
      ProductLocalDataSourceImpl.new,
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
    ..registerLazySingleton<OrderLocalDataSource>(OrderLocalDataSourceImpl.new)
    ..registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl()))
    ..registerLazySingleton(() => PlaceOrder(sl()))
    ..registerLazySingleton(() => GetOrders(sl()))
    ..registerLazySingleton(() => OrdersController(sl()))
    ..registerFactory(() => CheckoutController(sl()));
}

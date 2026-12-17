import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/posts/data/datasources/post_remote_data_source.dart';
import '../../features/posts/data/repositories/post_repository_impl.dart';
import '../../features/posts/domain/repositories/post_repository.dart';
import '../../features/posts/domain/usecases/get_post.dart';
import '../../features/posts/domain/usecases/get_posts.dart';
import '../../features/posts/presentation/controllers/post_detail_controller.dart';
import '../../features/posts/presentation/controllers/posts_controller.dart';
import '../network/dio_client.dart';
import '../router/app_router.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl
    ..registerLazySingleton<Dio>(buildDio)
    ..registerLazySingleton<GoRouter>(buildRouter);

  _initPosts();
}

void _initPosts() {
  sl
    // Data
    ..registerLazySingleton<PostRemoteDataSource>(
      () => PostRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PostRepository>(() => PostRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => GetPosts(sl()))
    ..registerLazySingleton(() => GetPost(sl()))
    // Presentation (new instance per screen)
    ..registerFactory(() => PostsController(sl()))
    ..registerFactory(() => PostDetailController(sl()));
}

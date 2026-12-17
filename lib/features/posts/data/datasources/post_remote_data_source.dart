import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/post_model.dart';

abstract interface class PostRemoteDataSource {
  /// Throws a ServerException / NetworkException on failure.
  Future<List<PostModel>> getPosts();
  Future<PostModel> getPost(int id);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  const PostRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<PostModel>> getPosts() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.posts);
      return res.data!
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  @override
  Future<PostModel> getPost(int id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.post(id));
      return PostModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

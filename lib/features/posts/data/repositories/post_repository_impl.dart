import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_remote_data_source.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl(this._remote);

  final PostRemoteDataSource _remote;

  @override
  Future<Result<List<Post>>> getPosts() => _guard(_remote.getPosts);

  @override
  Future<Result<Post>> getPost(int id) => _guard(() => _remote.getPost(id));

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }
}

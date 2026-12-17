import '../../../../core/result/result.dart';
import '../entities/post.dart';

abstract interface class PostRepository {
  Future<Result<List<Post>>> getPosts();
  Future<Result<Post>> getPost(int id);
}

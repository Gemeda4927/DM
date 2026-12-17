import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class GetPosts implements UseCase<List<Post>, NoParams> {
  const GetPosts(this._repository);

  final PostRepository _repository;

  @override
  Future<Result<List<Post>>> call(NoParams params) => _repository.getPosts();
}

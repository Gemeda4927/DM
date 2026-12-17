import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class GetPost implements UseCase<Post, int> {
  const GetPost(this._repository);

  final PostRepository _repository;

  @override
  Future<Result<Post>> call(int id) => _repository.getPost(id);
}

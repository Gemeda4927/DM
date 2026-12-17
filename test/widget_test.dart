import 'package:dm/core/error/failures.dart';
import 'package:dm/core/result/result.dart';
import 'package:dm/features/posts/domain/entities/post.dart';
import 'package:dm/features/posts/domain/repositories/post_repository.dart';
import 'package:dm/features/posts/domain/usecases/get_posts.dart';
import 'package:dm/features/posts/presentation/controllers/posts_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo implements PostRepository {
  _FakeRepo(this.result);

  final Result<List<Post>> result;

  @override
  Future<Result<List<Post>>> getPosts() async => result;

  @override
  Future<Result<Post>> getPost(int id) => throw UnimplementedError();
}

void main() {
  const post = Post(id: 1, userId: 1, title: 'Hello', body: 'World');

  test('PostsController loads posts on success', () async {
    final controller = PostsController(GetPosts(_FakeRepo(const Ok([post]))));
    await controller.load();
    expect(controller.posts, [post]);
    expect(controller.error, isNull);
    expect(controller.isLoading, isFalse);
  });

  test('PostsController exposes error on failure', () async {
    final controller = PostsController(
      GetPosts(_FakeRepo(const Err(NetworkFailure()))),
    );
    await controller.load();
    expect(controller.posts, isEmpty);
    expect(controller.error, 'No internet connection');
  });
}

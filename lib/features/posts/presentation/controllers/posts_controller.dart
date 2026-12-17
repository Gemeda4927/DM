import 'package:flutter/foundation.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_posts.dart';

class PostsController extends ChangeNotifier {
  PostsController(this._getPosts);

  final GetPosts _getPosts;

  bool isLoading = false;
  String? error;
  List<Post> posts = const [];

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _getPosts(const NoParams());
    result.when(
      ok: (data) => posts = data,
      err: (failure) => error = failure.message,
    );

    isLoading = false;
    notifyListeners();
  }
}

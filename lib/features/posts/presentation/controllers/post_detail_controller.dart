import 'package:flutter/foundation.dart';

import '../../domain/entities/post.dart';
import '../../domain/usecases/get_post.dart';

class PostDetailController extends ChangeNotifier {
  PostDetailController(this._getPost);

  final GetPost _getPost;

  bool isLoading = false;
  String? error;
  Post? post;

  Future<void> load(int id) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _getPost(id);
    result.when(
      ok: (data) => post = data,
      err: (failure) => error = failure.message,
    );

    isLoading = false;
    notifyListeners();
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/posts/presentation/pages/post_detail_page.dart';
import '../../features/posts/presentation/pages/posts_page.dart';
import 'route_names.dart';

GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/',
        name: RouteNames.posts,
        builder: (context, state) => const PostsPage(),
        routes: [
          GoRoute(
            path: 'posts/:id',
            name: RouteNames.postDetail,
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return PostDetailPage(postId: id);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),
  );
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../controllers/notifications_controller.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = sl<NotificationsController>();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => IconButton(
        style: IconButton.styleFrom(backgroundColor: AppColors.surfaceAlt),
        onPressed: () => context.push(RoutePaths.notifications),
        icon: Badge(
          isLabelVisible: controller.unreadCount > 0,
          backgroundColor: AppColors.primary,
          label: Text('${controller.unreadCount}'),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}

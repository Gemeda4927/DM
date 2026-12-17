import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/app_notification.dart';
import '../controllers/notifications_controller.dart';

/// Clean, list-style notifications grouped by Today / Yesterday / Earlier.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = sl<NotificationsController>();

    void open(AppNotification n) {
      controller.markRead(n.id);
      if (n.route == null) return;
      n.route == '/orders' ? context.go(n.route!) : context.push(n.route!);
    }

    void remove(AppNotification n) {
      controller.delete(n.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Notification deleted'),
            action: SnackBarAction(
              label: 'UNDO',
              textColor: AppColors.gold,
              onPressed: () => controller.restore(n),
            ),
          ),
        );
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final groups = _groupByDay(controller.visible);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (controller.unreadCount > 0)
                TextButton(
                  onPressed: controller.markAllRead,
                  child: const Text('Read all'),
                ),
              const SizedBox(width: 8),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(46),
              child: _Tabs(controller: controller),
            ),
          ),
          body: groups.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications',
                  message:
                      'Deals, new arrivals and order updates show up here.',
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final entry in groups.entries) ...[
                      _GroupLabel(entry.key),
                      for (final n in entry.value)
                        Dismissible(
                          key: ValueKey(n.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => remove(n),
                          background: Container(
                            color: AppColors.danger,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.white,
                            ),
                          ),
                          child: _NotificationRow(
                            notification: n,
                            onTap: () => open(n),
                          ),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  static Map<String, List<AppNotification>> _groupByDay(
    List<AppNotification> items,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final groups = <String, List<AppNotification>>{};
    for (final n in items) {
      final label = !n.createdAt.isBefore(today)
          ? 'Today'
          : !n.createdAt.isBefore(yesterday)
          ? 'Yesterday'
          : 'Earlier';
      groups.putIfAbsent(label, () => []).add(n);
    }
    return groups;
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.controller});

  final NotificationsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final f in NotificationFilter.values)
            InkWell(
              onTap: () => controller.setFilter(f),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: controller.filter == f
                          ? AppColors.primary
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  f.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: controller.filter == f
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: controller.filter == f
                        ? AppColors.ink
                        : AppColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  static IconData _iconFor(NotificationType type) => switch (type) {
    NotificationType.order => Icons.receipt_long_outlined,
    NotificationType.promo => Icons.local_offer_outlined,
    NotificationType.newArrival => Icons.auto_awesome_outlined,
    NotificationType.priceDrop => Icons.trending_down_rounded,
    NotificationType.delivery => Icons.local_shipping_outlined,
  };

  String get _time {
    final diff = DateTime.now().difference(notification.createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final unread = !n.isRead;
    final icon = _iconFor(n.type);

    return Material(
      color: unread
          ? AppColors.primarySoft.withValues(alpha: 0.6)
          : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Leading(imageUrl: n.imageUrl, icon: icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      n.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    if (n.newPrice != null && n.oldPrice != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            formatEtb(n.newPrice!),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formatEtb(n.oldPrice!),
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _time,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (unread)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Product photo with a small type badge, or a plain icon circle.
class _Leading extends StatelessWidget {
  const _Leading({required this.imageUrl, required this.icon});

  final String? imageUrl;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null) {
      return SizedBox(
        width: 56,
        height: 56,
        child: Align(
          alignment: Alignment.topLeft,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
        ),
      );
    }
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 52,
              height: 52,
              child: AppNetworkImage(imageUrl!),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(icon, size: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

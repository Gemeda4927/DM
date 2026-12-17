import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../domain/entities/delivery.dart';
import '../../domain/entities/payment_method.dart';
import '../controllers/orders_controller.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = sl<OrdersController>().byId(orderId);
    final theme = Theme.of(context);

    final paymentNote = switch (order?.request.paymentMethod) {
      PaymentMethod.telebirr => 'We will send a telebirr payment request to your phone after we confirm your order.',
      PaymentMethod.cbeBirr => 'We will share our CBE Birr details when we call to confirm your order.',
      _ =>
        'Please have the exact amount ready in cash when your order arrives.',
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (context, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 56,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Order placed!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Thank you for shopping with DM Beauty.\nWe will call you shortly to confirm.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const SizedBox(height: 28),
              if (order != null)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _Line('Order number', order.id, bold: true),
                      _Line('Items', '${order.itemCount}'),
                      _Line('Deliver to', order.request.city),
                      _Line('Estimated', Delivery.etaFor(order.request.city)),
                      _Line('Payment', order.request.paymentMethod.label),
                      if (order.request.giftWrap)
                        _Line(
                          'Gift wrap',
                          '+${formatEtb(order.request.giftWrapFee)}',
                        ),
                      const Divider(height: 22),
                      _Line('Total', formatEtb(order.total), bold: true),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      paymentNote,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              FilledButton(
                onPressed: () => context.go(RoutePaths.orders),
                child: const Text('Track my order'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => context.go(RoutePaths.shop),
                child: const Text('Continue shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

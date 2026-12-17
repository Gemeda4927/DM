import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../core/widgets/summary_row.dart';
import '../../../orders/domain/entities/delivery.dart';
import '../../domain/entities/cart_item.dart';
import '../controllers/cart_controller.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = sl<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My cart'),
        actions: [
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) => cart.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: cart.clear,
                    child: const Text(
                      'Clear',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Find wigs, braids and beauty products you love.',
              actionLabel: 'Start shopping',
              onAction: () => context.go(RoutePaths.shop),
            );
          }

          final remaining = Delivery.freeDeliveryThreshold - cart.subtotal;

          return Column(
            children: [
              if (remaining > 0)
                _FreeDeliveryBar(
                  progress: cart.subtotal / Delivery.freeDeliveryThreshold,
                  remaining: remaining,
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 28),
                  itemBuilder: (context, i) =>
                      _CartTile(item: cart.items[i], cart: cart),
                ),
              ),
              _Summary(subtotal: cart.subtotal),
            ],
          );
        },
      ),
    );
  }
}

class _FreeDeliveryBar extends StatelessWidget {
  const _FreeDeliveryBar({required this.progress, required this.remaining});

  final double progress;
  final double remaining;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Add ${formatEtb(remaining)} more for free delivery',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 6,
              backgroundColor: Colors.white,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item, required this.cart});

  final CartItem item;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    return GestureDetector(
      onTap: () => context.push(RoutePaths.product(p.id)),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 88,
              height: 88,
              child: AppNetworkImage(p.imageUrl),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => cart.remove(p),
                      child: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  p.brand,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatEtb(item.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    QuantityStepper(
                      compact: true,
                      value: item.quantity,
                      max: p.stock,
                      onChanged: (q) => cart.setQuantity(p, q),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final fee = Delivery.feeFor(Delivery.defaultCity, subtotal);
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          SummaryRow(label: 'Subtotal', value: formatEtb(subtotal)),
          const SizedBox(height: 6),
          SummaryRow(
            label: 'Delivery (Addis Ababa)',
            value: fee == 0 ? 'Free' : formatEtb(fee),
          ),
          const SizedBox(height: 12),
          SummaryRow(
            label: 'Total',
            value: formatEtb(subtotal + fee),
            emphasize: true,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.push(RoutePaths.checkout),
            child: const Text('Proceed to checkout'),
          ),
        ],
      ),
    );
  }
}

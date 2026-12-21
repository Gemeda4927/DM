import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/summary_row.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../notifications/presentation/controllers/notifications_controller.dart';
import '../../domain/entities/delivery.dart';
import '../../domain/entities/gift_wrap.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/payment_method.dart';
import '../controllers/checkout_controller.dart';
import '../controllers/orders_controller.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(text: sl<AuthController>().user?.name);
  final _phone = TextEditingController(text: sl<AuthController>().user?.phone);
  final _address = TextEditingController();
  final _note = TextEditingController();
  final _giftMessage = TextEditingController();

  final CartController _cart = sl<CartController>();
  late final CheckoutController _checkout = sl<CheckoutController>();

  /// Ethiopian mobile numbers: 09XXXXXXXX / 07XXXXXXXX or +2519… / +2517…
  static final _phoneRegex = RegExp(r'^(\+251|0)[79]\d{8}$');

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _note, _giftMessage]) {
      c.dispose();
    }
    _checkout.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final fee = Delivery.feeFor(_checkout.city, _cart.subtotal);
    final order = await _checkout.submit(
      OrderRequest(
        items: _cart.items,
        customerName: _name.text.trim(),
        phone: _phone.text.replaceAll(' ', ''),
        city: _checkout.city,
        address: _address.text.trim(),
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        paymentMethod: _checkout.paymentMethod,
        deliveryFee: fee,
        giftWrap: _checkout.giftWrap,
        giftMessage: _checkout.giftWrap && _giftMessage.text.trim().isNotEmpty
            ? _giftMessage.text.trim()
            : null,
      ),
    );
    if (!mounted) return;
    if (order == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_checkout.error ?? 'Failed')));
      return;
    }
    _cart.clear();
    await sl<OrdersController>().load();
    await sl<NotificationsController>().orderPlaced(order);
    if (mounted) context.go(RoutePaths.orderSuccess(order.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_cart, _checkout]),
        builder: (context, _) {
          if (_cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Nothing to check out',
              message: 'Add products to your cart first.',
              actionLabel: 'Go shopping',
              onAction: () => context.go(RoutePaths.shop),
            );
          }
          final fee = Delivery.feeFor(_checkout.city, _cart.subtotal);
          final total = _cart.subtotal + fee + _checkout.giftWrapFee;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const _StepTitle(
                  icon: Icons.person_outline_rounded,
                  title: 'Contact details',
                ),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Full name',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Please enter your full name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                  ],
                  decoration: const InputDecoration(
                    hintText: '09XX XXX XXX',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) =>
                      _phoneRegex.hasMatch((v ?? '').replaceAll(' ', ''))
                      ? null
                      : 'Enter a valid Ethiopian number (09… or 07…)',
                ),
                const SizedBox(height: 26),
                const _StepTitle(
                  icon: Icons.location_on_outlined,
                  title: 'Delivery address',
                ),
                DropdownButtonFormField<String>(
                  initialValue: _checkout.city,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  items: Delivery.cities
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (c) => _checkout.setCity(c!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  textInputAction: TextInputAction.next,
                  maxLines: 2,
                  minLines: 1,
                  decoration: const InputDecoration(
                    hintText: 'Sub-city, woreda, nearby landmark',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? 'Please describe where to deliver'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _note,
                  decoration: const InputDecoration(
                    hintText: 'Note for the rider (optional)',
                    prefixIcon: Icon(Icons.sticky_note_2_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Estimated delivery: ${Delivery.etaFor(_checkout.city)}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                const _StepTitle(
                  icon: Icons.card_giftcard_rounded,
                  title: 'Gift wrapping',
                ),
                _GiftWrapCard(
                  selected: _checkout.giftWrap,
                  onChanged: _checkout.setGiftWrap,
                  messageController: _giftMessage,
                ),
                const SizedBox(height: 26),
                const _StepTitle(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Payment method',
                ),
                ...PaymentMethod.values.map(
                  (m) => _PaymentTile(
                    method: m,
                    selected: _checkout.paymentMethod == m,
                    onTap: () => _checkout.setPaymentMethod(m),
                  ),
                ),
                const SizedBox(height: 18),
                const _StepTitle(
                  icon: Icons.receipt_long_outlined,
                  title: 'Order summary',
                ),
                ..._cart.items.map(
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: AppNetworkImage(i.product.imageUrl),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${i.quantity} × ${i.product.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          formatEtb(i.total),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 24),
                SummaryRow(label: 'Subtotal', value: formatEtb(_cart.subtotal)),
                const SizedBox(height: 6),
                SummaryRow(
                  label: 'Delivery (${_checkout.city})',
                  value: fee == 0 ? 'Free' : formatEtb(fee),
                ),
                if (_checkout.giftWrap) ...[
                  const SizedBox(height: 6),
                  SummaryRow(
                    label: 'Gift wrap',
                    value: formatEtb(_checkout.giftWrapFee),
                  ),
                ],
                const SizedBox(height: 12),
                SummaryRow(
                  label: 'Total',
                  value: formatEtb(total),
                  emphasize: true,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _checkout.isSubmitting ? null : _submit,
                  child: _checkout.isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text('Place order  ·  ${formatEtb(total)}'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _GiftWrapCard extends StatelessWidget {
  const _GiftWrapCard({
    required this.selected,
    required this.onChanged,
    required this.messageController,
  });

  final bool selected;
  final ValueChanged<bool> onChanged;
  final TextEditingController messageController;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? AppColors.primarySoft : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.6 : 1.2,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => onChanged(!selected),
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFFC94F86)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.redeem_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gift wrap this order  ·  +${formatEtb(GiftWrap.fee)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        GiftWrap.description,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: selected,
                  onChanged: onChanged,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: selected
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: TextField(
                      controller: messageController,
                      maxLength: GiftWrap.maxMessageLength,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Gift message for the card (optional), e.g. Melkam Lidet!',
                        fillColor: Colors.white,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 22),
                          child: Icon(Icons.edit_note_rounded),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (method) {
    PaymentMethod.cashOnDelivery => Icons.payments_outlined,
    PaymentMethod.telebirr => Icons.phone_android_rounded,
    PaymentMethod.cbeBirr => Icons.account_balance_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_icon, color: AppColors.ink, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.subtitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/presentation/widgets/cart_icon_button.dart';
import '../../../favorites/presentation/widgets/save_button.dart';
import '../../domain/entities/product.dart';
import '../controllers/product_detail_controller.dart';
import '../widgets/product_gallery.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final ProductDetailController _controller = sl<ProductDetailController>()
    ..load(widget.productId);
  final CartController _cart = sl<CartController>();
  final PageController _gallery = PageController();
  final ValueNotifier<int> _imageIndex = ValueNotifier(0);

  @override
  void dispose() {
    _controller.dispose();
    _gallery.dispose();
    _imageIndex.dispose();
    super.dispose();
  }

  void _showImage(int i) {
    _imageIndex.value = i;
    _gallery.animateToPage(
      i,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _addToCart(Product product) {
    _cart.add(product, quantity: _controller.quantity);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${_controller.quantity} to your cart'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _orderNow(Product product) {
    if (_cart.quantityOf(product) == 0) {
      _cart.add(product, quantity: _controller.quantity);
    }
    context.push(RoutePaths.checkout);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final product = _controller.product;
        if (product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: _controller.error != null
                ? EmptyState(
                    icon: Icons.error_outline,
                    title: 'Not found',
                    message: _controller.error!,
                  )
                : const Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _ImageHeader(
                product: product,
                controller: _gallery,
                index: _imageIndex,
              ),
              SliverToBoxAdapter(
                child: _Info(
                  product: product,
                  quantity: _controller.quantity,
                  onQuantity: _controller.setQuantity,
                  thumbnails: GalleryThumbnails(
                    images: product.gallery,
                    index: _imageIndex,
                    onSelected: _showImage,
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _BottomBar(
            product: product,
            total: product.price * _controller.quantity,
            onAdd: () => _addToCart(product),
            onOrder: () => _orderNow(product),
          ),
        );
      },
    );
  }
}

class _ImageHeader extends StatelessWidget {
  const _ImageHeader({
    required this.product,
    required this.controller,
    required this.index,
  });

  final Product product;
  final PageController controller;
  final ValueNotifier<int> index;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: MediaQuery.sizeOf(context).width,
      pinned: true,
      backgroundColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(6),
        child: IconButton(
          style: IconButton.styleFrom(backgroundColor: Colors.white),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
      ),
      actions: [
        SaveButton(productId: product.id, size: 22),
        const Padding(
          padding: EdgeInsets.only(left: 6, right: 12),
          child: CartIconButton(background: Colors.white),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: ProductGallery(
          images: product.gallery,
          heroTag: 'product-${product.id}',
          controller: controller,
          index: index,
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({
    required this.product,
    required this.quantity,
    required this.onQuantity,
    required this.thumbnails,
  });

  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantity;
  final Widget thumbnails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.gallery.length > 1) ...[
            thumbnails,
            const SizedBox(height: 20),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  product.brand.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StockChip(product: product),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ...List.generate(
                5,
                (i) => Icon(
                  i < product.rating.round()
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 18,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${product.rating.toStringAsFixed(1)}  ·  ${product.reviews} reviews',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                formatEtb(product.price),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              if (product.onSale) ...[
                const SizedBox(width: 10),
                Text(
                  formatEtb(product.oldPrice!),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.muted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Save ${product.discountPercent}%',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Quantity',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              QuantityStepper(
                value: quantity,
                max: product.stock,
                onChanged: onQuantity,
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Divider(),
          const SizedBox(height: 18),
          Text(
            'About this product',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          ...product.details.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(d, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _PerksRow(),
        ],
      ),
    );
  }
}

class _StockChip extends StatelessWidget {
  const _StockChip({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final low = product.stock <= 10;
    final color = !product.inStock
        ? AppColors.danger
        : (low ? AppColors.gold : AppColors.success);
    final label = !product.inStock
        ? 'Out of stock'
        : (low ? 'Only ${product.stock} left' : 'In stock');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PerksRow extends StatelessWidget {
  const _PerksRow();

  @override
  Widget build(BuildContext context) {
    Widget perk(IconData icon, String title, String sub) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );

    return Row(
      children: [
        perk(Icons.local_shipping_outlined, 'Fast delivery', 'Addis: 1 day'),
        const SizedBox(width: 10),
        perk(Icons.verified_outlined, 'Original', '100% genuine'),
        const SizedBox(width: 10),
        perk(Icons.payments_outlined, 'Pay later', 'Cash or telebirr'),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.product,
    required this.total,
    required this.onAdd,
    required this.onOrder,
  });

  final Product product;
  final double total;
  final VoidCallback onAdd;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: product.inStock ? onAdd : null,
              child: const Icon(Icons.add_shopping_cart_rounded),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: product.inStock ? onOrder : null,
              child: Text('Order now  ·  ${formatEtb(total)}'),
            ),
          ),
        ],
      ),
    );
  }
}
